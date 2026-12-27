// Região de desfoque, ciclo das superfícies e pedidos de quadro sem mouse.
// O KWin é simulado; a validação visual exige uma sessão Wayland real.
#include <QGuiApplication>
#include <QQuickWindow>
#include <QSignalSpy>
#include <QTest>
#include <KWindowEffects>

#include "roundedregion.h"
#include "windowblur.h"

class UpdateWindow : public QWindow
{
public:
    int updates = 0;
    bool event(QEvent *event) override
    {
        if (event->type() == QEvent::UpdateRequest)
            ++updates;
        return QWindow::event(event);
    }
};

class TestBlur : public QObject
{
    Q_OBJECT
private slots:
    void init()
    {
        KWindowEffects::blurCalls = 0;
        KWindowEffects::disableCalls = 0;
        KWindowEffects::availabilityCalls = 0;
        KWindowEffects::available = true;
        KWindowEffects::lastWindow = nullptr;
        KWindowEffects::lastRegion = {};
    }

    void roundedThenMaximizedAndRestored()
    {
        QWindow w;
        w.resize(400, 300);
        w.show();
        WindowBlur blur;
        blur.setWindow(&w);
        blur.setRadius(18);
        QTRY_COMPARE(KWindowEffects::blurCalls, 1);
        QCOMPARE(KWindowEffects::lastRegion, Perspicio::roundedRegion(QSize(400, 300), 18));
        QVERIFY(blur.available());

        // A geometria e os cantos mudam juntos; a primeira atualização contém
        // a região final. QRegion nula = superfície inteira no KWindowEffects.
        w.resize(800, 600);
        blur.setRadius(0);
        QTRY_COMPARE(KWindowEffects::blurCalls, 2);
        QVERIFY(KWindowEffects::lastRegion.isEmpty());

        // Alterar o tamanho com cantos retos não exige reenviar uma região:
        // ela continua cobrindo toda a superfície, qualquer que seja o tamanho.
        w.resize(960, 720);
        QTest::qWait(30);
        QCOMPARE(KWindowEffects::blurCalls, 2);

        w.resize(400, 300);
        blur.setRadius(18);
        QTRY_COMPARE(KWindowEffects::blurCalls, 3);
        QCOMPARE(KWindowEffects::lastRegion, Perspicio::roundedRegion(QSize(400, 300), 18));
    }

    void groupsGeometryChangesAndAvoidsDuplicates()
    {
        QWindow w;
        w.resize(400, 300);
        w.show();
        WindowBlur blur;
        blur.setWindow(&w);
        blur.setRadius(18);
        QTRY_COMPARE(KWindowEffects::blurCalls, 1);

        w.resize(500, 320);
        w.resize(520, 340);
        w.resize(600, 400);
        blur.setRadius(10);
        QTRY_COMPARE(KWindowEffects::blurCalls, 2);
        QCOMPARE(KWindowEffects::lastRegion, Perspicio::roundedRegion(QSize(600, 400), 10));

        w.resize(601, 400);
        w.resize(600, 400);
        blur.setRadius(10);
        QTest::qWait(30);
        QCOMPARE(KWindowEffects::blurCalls, 2);

        w.showMinimized();
        QTest::qWait(30);
        w.showNormal();
        QTest::qWait(60);
        QCOMPARE(KWindowEffects::blurCalls, 2);

        // Mostrar de novo força o envio, inclusive quando o tamanho não mudou.
        w.hide();
        QTest::qWait(10);
        w.show();
        QTRY_COMPARE(KWindowEffects::blurCalls, 3);
    }

    void regionChangeRequestsFrameWithoutInput()
    {
        UpdateWindow w;
        w.resize(400, 300);
        w.show();
        QVERIFY(QTest::qWaitForWindowExposed(&w));
        WindowBlur blur;
        blur.setWindow(&w);
        blur.setRadius(18);
        QTRY_COMPARE(KWindowEffects::blurCalls, 1);
        QTRY_VERIFY(w.updates > 0);

        const int before = w.updates;
        // Alteração apenas do desfoque, sem alterar o tamanho ou mover o mouse.
        blur.setRadius(12);
        QTRY_COMPARE(KWindowEffects::blurCalls, 2);
        QTRY_VERIFY(w.updates > before);
        const int settled = w.updates;
        QTest::qWait(100);
        QCOMPARE(w.updates, settled); // nada fica redesenhando uma janela parada
    }

    void softwareQuickFrameWithoutInput()
    {
        QQuickWindow w;
        w.resize(400, 300);
        w.show();
        QVERIFY(QTest::qWaitForWindowExposed(&w));
        QSignalSpy frames(&w, &QQuickWindow::frameSwapped);
        WindowBlur blur;
        blur.setWindow(&w);
        blur.setRadius(18);
        QTRY_COMPARE(KWindowEffects::blurCalls, 1);
        QTRY_VERIFY(frames.count() > 0);

        // Um quadro posterior deve acontecer mesmo sem mudar os pixels do QML.
        const auto before = frames.count();
        blur.setRadius(10);
        QTRY_COMPARE(KWindowEffects::blurCalls, 2);
        QTRY_VERIFY(frames.count() > before);
        const auto settled = frames.count();
        QTest::qWait(100);
        QCOMPARE(frames.count(), settled);
    }

    void firstMaximizedFrameHasWholeRegionDespiteOldRadius()
    {
        QQuickWindow w;
        w.resize(1000, 680);
        w.show();
        QVERIFY(QTest::qWaitForWindowExposed(&w));
        WindowBlur blur;
        blur.setWindow(&w);
        blur.setRadius(18);
        QTRY_COMPARE(KWindowEffects::blurCalls, 1);
        QCOMPARE(KWindowEffects::lastRegion.boundingRect(), QRect(0, 0, 1000, 680));

        // Reproduz a sequência observada no trace: o estado de maximização e
        // o tamanho chegam antes de o binding QML atualizar o raio.
        int maximizedFrames = 0;
        bool firstFrameCorrect = false;
        const auto c = connect(&w, &QQuickWindow::beforeFrameBegin, this, [&] {
            if (w.windowStates().testFlag(Qt::WindowMaximized)) {
                if (maximizedFrames++ == 0)
                    firstFrameCorrect = KWindowEffects::lastRegion.isEmpty();
            }
        });
        w.setWindowState(Qt::WindowMaximized);
        w.update();
        QTRY_VERIFY(maximizedFrames > 0);
        QVERIFY2(firstFrameCorrect, "Regiao antiga no primeiro quadro maximizado");
        QCOMPARE(blur.radius(), 18);
        QVERIFY(KWindowEffects::lastRegion.isEmpty());
        disconnect(c);

        // O binding tardio não gera outra região de tamanho antigo.
        const int beforeRadius = KWindowEffects::blurCalls;
        blur.setRadius(0);
        QTest::qWait(80);
        QCOMPARE(KWindowEffects::blurCalls, beforeRadius);
        w.showNormal();
        w.resize(1000, 680);
        blur.setRadius(18);
        QTRY_COMPARE(KWindowEffects::lastRegion.boundingRect(), QRect(0, 0, 1000, 680));
    }

    void firstResizedFrameHasNewRoundedRegion()
    {
        QQuickWindow w;
        w.resize(400, 300);
        w.show();
        QVERIFY(QTest::qWaitForWindowExposed(&w));
        WindowBlur blur;
        blur.setRadius(18);
        blur.setWindow(&w);
        QTRY_COMPARE(KWindowEffects::blurCalls, 1);
        bool checked = false;
        bool correct = false;
        connect(&w, &QQuickWindow::beforeFrameBegin, this, [&] {
            if (!checked && w.size() == QSize(600, 450)) {
                checked = true;
                correct = KWindowEffects::lastRegion == Perspicio::roundedRegion(w.size(), 18);
            }
        });
        w.resize(600, 450);
        w.update();
        QTRY_VERIFY(checked);
        QVERIFY2(correct, "Regiao desatualizada no primeiro quadro redimensionado");
    }

    void discoveryCompletesWithoutGeometryChange()
    {
        KWindowEffects::available = false;
        QWindow w;
        w.resize(200, 200);
        w.show();
        WindowBlur blur;
        QVERIFY(KWindowEffects::availabilityCalls > 0); // aquece a interface antes de aplicar
        QSignalSpy spy(&blur, &WindowBlur::availableChanged);
        blur.setWindow(&w);
        QTRY_VERIFY(KWindowEffects::availabilityCalls >= 2);
        QCOMPARE(KWindowEffects::blurCalls, 0);
        QVERIFY(!blur.available());

        // Simula uma interface descoberta depois do primeiro quadro.
        KWindowEffects::available = true;
        QTRY_COMPARE(KWindowEffects::blurCalls, 1);
        QVERIFY(blur.available());
        QCOMPARE(spy.count(), 1);
    }

    void stoppedEffectDoesNotPollForever()
    {
        KWindowEffects::available = false;
        QWindow w;
        w.resize(200, 200);
        w.show();
        WindowBlur blur;
        blur.setWindow(&w);
        QTest::qWait(450); // as duas reconsultas de abertura já terminaram
        QVERIFY(!blur.available());
        QCOMPARE(KWindowEffects::blurCalls, 0);
        const int checks = KWindowEffects::availabilityCalls;
        QTest::qWait(300);
        QCOMPARE(KWindowEffects::availabilityCalls, checks);
        KWindowEffects::available = true;
        w.resize(210, 200);
        QTRY_COMPARE(KWindowEffects::blurCalls, 1);
        QVERIFY(blur.available());
    }

    void destroyedWindowClearsState()
    {
        WindowBlur blur;
        auto *w = new QWindow;
        w->resize(400, 300);
        w->show();
        blur.setWindow(w);
        QTRY_COMPARE(KWindowEffects::blurCalls, 1);
        QVERIFY(blur.available());
        // Destruir a superfície enquanto ainda há atualização agendada.
        w->resize(800, 600);
        delete w;
        QVERIFY(!blur.window());
        QVERIFY(!blur.available());
        QTest::qWait(100);
        QCOMPARE(KWindowEffects::blurCalls, 1);
    }

    void newWindowReleasesPreviousRegion()
    {
        QWindow first;
        QWindow second;
        first.resize(400, 300);
        second.resize(500, 400);
        first.show();
        second.show();
        WindowBlur blur;
        blur.setRadius(18);
        blur.setWindow(&first);
        QTRY_COMPARE(KWindowEffects::blurCalls, 1);
        QCOMPARE(KWindowEffects::lastWindow, &first);
        blur.setWindow(&second);
        QCOMPARE(KWindowEffects::disableCalls, 1);
        QTRY_COMPARE(KWindowEffects::blurCalls, 2);
        QCOMPARE(KWindowEffects::lastWindow, &second);
        QCOMPARE(KWindowEffects::lastRegion, Perspicio::roundedRegion(second.size(), 18));
        blur.setWindow(nullptr);
        QCOMPARE(KWindowEffects::disableCalls, 2);
        QVERIFY(!blur.available());
        QTest::qWait(60);
        QCOMPARE(KWindowEffects::blurCalls, 2);
    }
};

QTEST_MAIN(TestBlur)
#include "tst_blur.moc"
