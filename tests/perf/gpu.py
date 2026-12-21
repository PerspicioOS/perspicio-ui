"""Renderiza a cena com o pipeline de GPU (RHI/OpenGL via Mesa) e conta lotes de desenho.
Uso: gpu.py <import_path> <cena: main|menu>"""
import os, sys, time, json
HERE = os.path.dirname(os.path.abspath(__file__))
os.environ.pop('QT_QUICK_BACKEND', None)
os.environ['QT_QUICK_CONTROLS_STYLE'] = 'Basic'
from PySide6.QtCore import QUrl, QTimer, QObject, QMetaObject
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine
imp, scene = sys.argv[1], sys.argv[2]
app = QGuiApplication(['gpu'])
eng = QQmlApplicationEngine(); eng.addImportPath(imp)
eng.rootContext().setContextProperty('variant', 'normal')
eng.rootContext().setContextProperty('iconUrl', QUrl.fromLocalFile(os.path.join(HERE, 'icon.svg')))
eng.load(QUrl.fromLocalFile(os.path.join(HERE, 'scene.qml')))
win = eng.rootObjects()[0]
n = [0]; t = [0.0]
def before(): t[0] = time.perf_counter()
win.beforeRendering.connect(before)
def after():
    n[0] += 1
win.afterRendering.connect(after)
def go():
    if scene == 'menu': QMetaObject.invokeMethod(win, 'openMenu')
    QTimer.singleShot(500, lambda: app.quit())
QTimer.singleShot(800, go)
app.exec()
