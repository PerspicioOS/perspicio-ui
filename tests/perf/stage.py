"""Monta uma cópia do módulo Perspicio.UI para rodar no PySide6 (sem o plugin C++).
Uso: stage.py <raiz-do-projeto> <saida>. O qmldir é gerado a partir da lista QML_FILES do
CMakeLists do módulo; WindowBlur e SystemPreferences viram stubs QML com as mesmas propriedades."""
import os, re, shutil, sys
root, out = sys.argv[1], sys.argv[2]
src = os.path.join(root, 'qml', 'Perspicio', 'UI')
dst = os.path.join(out, 'Perspicio', 'UI')
shutil.rmtree(out, ignore_errors=True)
shutil.copytree(src, dst, ignore=shutil.ignore_patterns('CMakeLists.txt'))
os.makedirs(os.path.join(dst, 'stubs'), exist_ok=True)
open(os.path.join(dst, 'stubs', 'WindowBlur.qml'), 'w').write(
    'import QtQuick\nQtObject { property var window; property int radius; readonly property bool available: false }\n')
open(os.path.join(dst, 'stubs', 'SystemPreferences.qml'), 'w').write(
    'import QtQuick\nQtObject { readonly property bool reduceMotion: false }\n')
cm = open(os.path.join(src, 'CMakeLists.txt')).read()
files = re.findall(r'^\s+(\w+/\w+\.qml)\s*$', cm, re.M)
lines = ['module Perspicio.UI']
for f in files:
    name = os.path.splitext(os.path.basename(f))[0]
    single = 'pragma Singleton' in open(os.path.join(src, f)).read()
    lines.append(('singleton ' if single else '') + f'{name} 0.1 {f}')
lines += ['WindowBlur 0.1 stubs/WindowBlur.qml', 'SystemPreferences 0.1 stubs/SystemPreferences.qml']
open(os.path.join(dst, 'qmldir'), 'w').write('\n'.join(lines) + '\n')
print('staged', len(files), 'files ->', out)
