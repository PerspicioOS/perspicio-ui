// Perspicio UI Gallery — vitrine e bancada de testes visuais do Perspicio UI.
#include <QGuiApplication>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QUrl>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setOrganizationName("Perspicio");
    app.setApplicationName("perspicio-ui-gallery");
    app.setApplicationDisplayName("Perspicio UI Gallery");
    app.setApplicationVersion(GALLERY_VERSION);
    app.setDesktopFileName("perspicio-ui-gallery");
    app.setWindowIcon(QIcon::fromTheme("perspicio-ui-gallery",
                                       QIcon(":/qt/qml/PerspicioGallery/perspicio-ui-gallery.svg")));

    // Estilo "Basic": o mais leve; o visual fica todo por conta do Perspicio UI (igual ao Fine)
    QQuickStyle::setStyle("Basic");

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("galleryVersion", QStringLiteral(GALLERY_VERSION));
    engine.rootContext()->setContextProperty(
        "galleryIcon", QUrl("qrc:/qt/qml/PerspicioGallery/perspicio-ui-gallery.svg"));
    engine.rootContext()->setContextProperty("startPage", qEnvironmentVariableIntValue("PUI_GALLERY_PAGE"));
    engine.rootContext()->setContextProperty("startScheme", qEnvironmentVariable("PUI_GALLERY_SCHEME"));

    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed,
                     &app, [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    engine.loadFromModule("PerspicioGallery", "Main");
    return app.exec();
}
