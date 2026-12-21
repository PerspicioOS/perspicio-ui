// Testa quando o WindowBlur envia a região de desfoque ao KWin (com o KWin simulado).
#include <QGuiApplication>
#include <QSignalSpy>
#include <QTest>
#include <KWindowEffects>

#include "roundedregion.h"
#include "windowblur.h"

class TestBlur : public QObject
{
    Q_OBJECT
private slots:
    void init() { KWindowEffects::blurCalls = 0; KWindowEffects::available = true; }

    void appliesOnceAndOnlyWhenSomethingChanges()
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

        // minimizar e restaurar sem mudar tamanho nem raio: nada a reenviar
        w.showMinimized();
        QTest::qWait(60);
        w.showNormal();
        QTest::qWait(100);
        QCOMPARE(KWindowEffects::blurCalls, 1);

        w.resize(500, 300);
        QTRY_COMPARE(KWindowEffects::blurCalls, 2);
        blur.setRadius(0);                       // maximizada: cantos retos
        QTRY_COMPARE(KWindowEffects::blurCalls, 3);
        QCOMPARE(KWindowEffects::lastRegion, QRegion(0, 0, 500, 300));

        // esconder e mostrar de novo: a superfície pode ter sido recriada, reaplica
        w.hide();
        QTest::qWait(20);
        w.show();
        QTRY_COMPARE(KWindowEffects::blurCalls, 4);
    }

    void unavailableEffect()
    {
        KWindowEffects::available = false;
        QWindow w;
        w.resize(200, 200);
        w.show();
        WindowBlur blur;
        QSignalSpy spy(&blur, &WindowBlur::availableChanged);
        blur.setWindow(&w);
        QTest::qWait(100);
        QCOMPARE(KWindowEffects::blurCalls, 0);
        QVERIFY(!blur.available());

        // o efeito volta (usuário religou o desfoque): aplica no próximo ajuste
        KWindowEffects::available = true;
        w.resize(210, 200);
        QTRY_COMPARE(KWindowEffects::blurCalls, 1);
        QVERIFY(blur.available());
        QCOMPARE(spy.count(), 1);
    }
};

QTEST_MAIN(TestBlur)
#include "tst_blur.moc"
