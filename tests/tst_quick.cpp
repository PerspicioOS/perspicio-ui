// Testes QML do Perspicio UI (Qt Quick Test). Rode com: ctest --output-on-failure
#include <QtQuickTest/quicktest.h>
#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QKeyEvent>
#include <QMouseEvent>
#include <QPointer>
#include <QQmlContext>
#include <QQmlEngine>
#include <QQuickItem>
#include <QQuickStyle>
#include <QQuickWindow>
#include <QTemporaryDir>

// Ajudantes dos testes do PFileDialog (só existem neste executável de testes).
// sendKey/sendClick entregam o evento na hora, sem rodar a fila de eventos: assim, o estado
// "lendo a pasta" ou "consultando o nome" continua o mesmo durante a verificação, qualquer que
// seja a velocidade do disco. Isso substitui qualquer atraso artificial no módulo distribuído.
class FileDialogTest : public QObject
{
    Q_OBJECT
public:
    Q_INVOKABLE void sendKey(QQuickItem *target, int key, int modifiers = 0, const QString &text = QString())
    {
        if (!target || !target->window())
            return;
        // A janela é guardada antes: a tecla pode fechar o diálogo e tirar o item da janela
        const QPointer<QQuickWindow> window = target->window();
        target->forceActiveFocus();
        QKeyEvent press(QEvent::KeyPress, key, Qt::KeyboardModifiers(modifiers), text);
        QCoreApplication::sendEvent(window, &press);
        if (!window)
            return;
        QKeyEvent release(QEvent::KeyRelease, key, Qt::KeyboardModifiers(modifiers), text);
        QCoreApplication::sendEvent(window, &release);
    }
    Q_INVOKABLE void sendClick(QQuickItem *target, int clicks = 1)
    {
        if (!target || !target->window())
            return;
        const QPointer<QQuickWindow> window = target->window();
        const QPointF scene = target->mapToScene(QPointF(target->width() / 2, target->height() / 2));
        const QPointF global = window->mapToGlobal(scene);
        for (int i = 0; i < clicks && window; ++i) {
            QMouseEvent press(QEvent::MouseButtonPress, scene, scene, global, Qt::LeftButton, Qt::LeftButton, Qt::NoModifier);
            press.setTimestamp(ulong(1000 + i * 40));
            QCoreApplication::sendEvent(window, &press);
            if (!window)
                return;
            QMouseEvent release(QEvent::MouseButtonRelease, scene, scene, global, Qt::LeftButton, Qt::NoButton, Qt::NoModifier);
            release.setTimestamp(ulong(1010 + i * 40));
            QCoreApplication::sendEvent(window, &release);
        }
    }
    Q_INVOKABLE bool createFile(const QString &path)
    {
        QFile f(path);
        return f.open(QIODevice::WriteOnly) && f.write("x") == 1;
    }
    Q_INVOKABLE bool createFolder(const QString &path) { return QDir().mkpath(path); }
    Q_INVOKABLE bool removePath(const QString &path)
    {
        return QFileInfo(path).isDir() ? QDir(path).removeRecursively() : QFile::remove(path);
    }
};

class Setup : public QObject
{
    Q_OBJECT
public slots:
    void applicationAvailable()
    {
        QQuickStyle::setStyle("Basic");
        // Pasta de exemplo para os testes do PFileDialog (apagada no fim)
        QDir d(m_dir.path());
        d.mkdir(QStringLiteral("Projetos"));
        d.mkdir(QStringLiteral("Projetos/Site"));
        d.mkdir(QStringLiteral("fotos"));
        for (const char *name : {"foto 1.png", "foto 2.jpg", "notas.txt", "relatorio.pdf", ".oculto"}) {
            QFile f(d.filePath(QString::fromUtf8(name)));
            if (f.open(QIODevice::WriteOnly))
                f.write("x");
        }
    }
    void qmlEngineAvailable(QQmlEngine *engine)
    {
        engine->addImportPath(QStringLiteral(PUI_BUILD_QML_DIR));
        engine->rootContext()->setContextProperty(QStringLiteral("fileDialogTestDir"), m_dir.path());
        engine->rootContext()->setContextProperty(QStringLiteral("fileDialogTest"), &m_hooks);
    }

private:
    QTemporaryDir m_dir;
    FileDialogTest m_hooks;
};

QUICK_TEST_MAIN_WITH_SETUP(perspicio_ui, Setup)

#include "tst_quick.moc"
