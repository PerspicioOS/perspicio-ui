"""Roda todas as medições e imprime a mediana de N processos (cada medição num processo novo).
Uso: bench.py <pasta de módulos QML> <rótulo> [N]"""
import subprocess, json, statistics, sys, re, os
HERE = os.path.dirname(os.path.abspath(__file__))
imp, label, N = sys.argv[1], sys.argv[2], int(sys.argv[3]) if len(sys.argv) > 3 else 9
def run(args, env=None):
    out = subprocess.run(['python3', os.path.join(HERE, 'perf.py'), imp] + args, capture_output=True, text=True, timeout=90, env=env).stdout.strip().splitlines()
    return json.loads(out[-1])
def med(key, mode, variant='normal'):
    vals = [run([variant, mode])[key] for _ in range(N)]
    return statistics.median(vals)
run(['normal', 'start'])  # aquece o cache de QML
r = {}
starts = [run(['normal', 'start']) for _ in range(N)]
for k in ('load_ms', 'first_frame_ms', 'rss_delta_kb', 'qobjects'):
    r[k] = statistics.median(s[k] for s in starts)
r['svg_loaded_at_start'] = starts[0]['svg_loaded']
r['about_open_ms'] = med('about_open_ms', 'dialog')
for variant in ('normal', 'busy'):
    idles = [run([variant, 'idle']) for _ in range(3)]
    r[f'idle_cpu_ms_3s_{variant}'] = statistics.median(i['idle_cpu_ms_3s'] for i in idles)
    r[f'idle_frames_3s_{variant}'] = max(i['idle_frames_3s'] for i in idles)
def batches(scene):
    env = dict(os.environ, QSG_RENDERER_DEBUG='render')
    log = subprocess.run(['xvfb-run', '-a', '-s', '-screen 0 1280x800x24', 'python3', os.path.join(HERE, 'gpu.py'), imp, scene],
                         capture_output=True, text=True, timeout=90, env=env)
    log = log.stdout + log.stderr
    m = re.findall(r'Alpha: (\d+) nodes in (\d+) batches', log)
    o = re.findall(r'Opaque: (\d+) nodes in (\d+) batches', log)
    return int(m[-1][0]) + int(o[-1][0]), int(m[-1][1]) + int(o[-1][1])
r['gpu_nodes_main'], r['gpu_batches_main'] = batches('main')
r['gpu_nodes_menu'], r['gpu_batches_menu'] = batches('menu')
print(json.dumps({label: r}))
