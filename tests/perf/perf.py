"""Mede uma cena QML num processo novo. Saída: JSON com os números.
Uso: perf.py <import_path> <variant> <modo>   modo: start | idle | menu | dialog"""
import os, sys, time, json, resource
t_proc = time.perf_counter()
os.environ['QT_QPA_PLATFORM'] = 'offscreen'; os.environ['QT_QUICK_BACKEND'] = 'software'
os.environ['QT_QUICK_CONTROLS_STYLE'] = 'Basic'
from PySide6.QtCore import QUrl, QTimer, QObject, QMetaObject
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtQuick import QQuickWindow
imp, variant, mode = sys.argv[1], sys.argv[2], sys.argv[3]
app = QGuiApplication(['perf'])
eng = QQmlApplicationEngine(); eng.addImportPath(imp)
eng.rootContext().setContextProperty('variant', variant)
eng.rootContext().setContextProperty('iconUrl', QUrl.fromLocalFile(os.path.abspath(os.path.join(os.path.dirname(__file__), 'icon.svg'))))
def rss():
    for l in open('/proc/self/status'):
        if l.startswith('VmRSS'): return int(l.split()[1])
def cpu(): t = os.times(); return t.user + t.system
res = {}
base_rss = rss()
t0 = time.perf_counter()
eng.load(QUrl.fromLocalFile(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'scene.qml')))
t_loaded = time.perf_counter()
win = eng.rootObjects()[0]
frames = [0]
win.afterRendering.connect(lambda: frames.__setitem__(0, frames[0] + 1))
state = {'first': None}
def first():
    if state['first'] is None:
        state['first'] = time.perf_counter()
win.frameSwapped.connect(first)
win.afterRendering.connect(first)
def finish():
    print(json.dumps(res)); app.quit()
def after_settle():
    res['load_ms'] = (t_loaded - t0) * 1000
    res['first_frame_ms'] = ((state['first'] or time.perf_counter()) - t0) * 1000
    res['rss_kb'] = rss(); res['rss_delta_kb'] = res['rss_kb'] - base_rss
    res['qobjects'] = len(win.findChildren(QObject))
    maps = open('/proc/self/maps').read()
    res['svg_loaded'] = 'libQt6Svg' in maps
    if mode == 'start':
        finish()
    elif mode == 'idle':
        frames[0] = 0; c0 = cpu()
        def stop():
            res['idle_frames_3s'] = frames[0]; res['idle_cpu_ms_3s'] = (cpu() - c0) * 1000; finish()
        QTimer.singleShot(3000, stop)
    elif mode == 'menu':
        QMetaObject.invokeMethod(win, 'openMenu')
        def grab():
            res['qobjects_menu_open'] = len(win.findChildren(QObject))
            for _ in range(5): win.grabWindow()
            t = time.perf_counter()
            for _ in range(60): win.grabWindow()
            res['menu_frame_ms'] = (time.perf_counter() - t) * 1000 / 60
            finish()
        QTimer.singleShot(400, grab)
    elif mode == 'frame':
        for _ in range(5): win.grabWindow()
        t = time.perf_counter()
        for _ in range(60): win.grabWindow()
        res['frame_ms'] = (time.perf_counter() - t) * 1000 / 60
        finish()
    elif mode == 'dialog':
        t = time.perf_counter(); QMetaObject.invokeMethod(win, 'openAbout'); win.grabWindow()
        res['about_open_ms'] = (time.perf_counter() - t) * 1000
        res['svg_loaded_after_open'] = 'libQt6Svg' in open('/proc/self/maps').read()
        finish()
QTimer.singleShot(1200, after_settle)
app.exec()
