// Testes QML do Perspicio UI (Qt Quick Test). Rode com: ctest --output-on-failure
#include <QtQuickTest/quicktest.h>
#include <QQmlEngine>
#include <QQuickStyle>

class Setup : public QObject
{
    Q_OBJECT
public slots:
    void applicationAvailable() { QQuickStyle::setStyle("Basic"); }
    void qmlEngineAvailable(QQmlEngine *engine) { engine->addImportPath(QStringLiteral(PUI_BUILD_QML_DIR)); }
};

QUICK_TEST_MAIN_WITH_SETUP(perspicio_ui, Setup)

#include "tst_quick.moc"
