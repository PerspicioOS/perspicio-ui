#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setOrganizationName("Perspicio");
    app.setApplicationName("ola-perspicio");

    QQuickStyle::setStyle("Basic");   // como o Fine e o Iris: o visual vem do Perspicio UI

    QQmlApplicationEngine engine;
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed,
                     &app, [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    engine.loadFromModule("OlaPerspicio", "Main");
    return app.exec();
}
