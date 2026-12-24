// Testes QML do Perspicio UI (Qt Quick Test). Rode com: ctest --output-on-failure
#include <QtQuickTest/quicktest.h>
#include <QDir>
#include <QFile>
#include <QQmlContext>
#include <QQmlEngine>
#include <QQuickStyle>
#include <QTemporaryDir>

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
    }

private:
    QTemporaryDir m_dir;
};

QUICK_TEST_MAIN_WITH_SETUP(perspicio_ui, Setup)

#include "tst_quick.moc"
