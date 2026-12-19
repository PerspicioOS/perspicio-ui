// Testes da parte em C++ do Perspicio UI (região arredondada do desfoque e preferências do KDE).
#include <QTemporaryDir>
#include <QTest>

#include "roundedregion.h"
#include "systempreferences.h"

class TestNative : public QObject
{
    Q_OBJECT
private slots:
    void squareWhenRadiusZero()
    {
        const QRegion r = Perspicio::roundedRegion(QSize(100, 50), 0);
        QCOMPARE(r, QRegion(0, 0, 100, 50));
    }

    void cornersAreCut()
    {
        const QRegion r = Perspicio::roundedRegion(QSize(200, 100), 18);
        QVERIFY(!r.contains(QPoint(0, 0)));
        QVERIFY(!r.contains(QPoint(199, 0)));
        QVERIFY(!r.contains(QPoint(0, 99)));
        QVERIFY(!r.contains(QPoint(199, 99)));
        QVERIFY(r.contains(QPoint(100, 50)));     // miolo
        QVERIFY(r.contains(QPoint(100, 0)));      // meio da borda de cima
        QVERIFY(r.contains(QPoint(0, 50)));       // meio da borda esquerda
        QCOMPARE(r.boundingRect(), QRect(0, 0, 200, 100));
    }

    void symmetric()
    {
        const QSize size(120, 80);
        const QRegion r = Perspicio::roundedRegion(size, 18);
        for (int y = 0; y < size.height(); ++y)
            for (int x = 0; x < size.width(); ++x)
                QCOMPARE(r.contains(QPoint(x, y)), r.contains(QPoint(size.width() - 1 - x, size.height() - 1 - y)));
    }

    void radiusClampedToHalfSize()
    {
        // raio maior que a metade vira pílula: raio efetivo = 10 (metade da altura)
        const QRegion r = Perspicio::roundedRegion(QSize(30, 20), 100);
        QCOMPARE(r, Perspicio::roundedRegion(QSize(30, 20), 10));
        QVERIFY(r.contains(QPoint(15, 10)));
        QVERIFY(!r.contains(QPoint(0, 0)));
        QVERIFY(QRect(0, 0, 30, 20).contains(r.boundingRect()));
    }

    void animationFactor_data()
    {
        QTest::addColumn<QString>("content");
        QTest::addColumn<double>("expected");
        QTest::newRow("instantânea") << "[KDE]\nAnimationDurationFactor=0\n" << 0.0;
        QTest::newRow("normal") << "[General]\nColorScheme=BreezeDark\n[KDE]\nLookAndFeelPackage=org.kde.breeze\n" << 1.0;
        QTest::newRow("lenta") << "[KDE]\nAnimationDurationFactor=2\n" << 2.0;
        QTest::newRow("outro grupo") << "[Outro]\nAnimationDurationFactor=0\n[KDE]\n" << 1.0;
        QTest::newRow("chave com marcador") << "[KDE]\nAnimationDurationFactor[$e]=0\n" << 0.0;
        QTest::newRow("valor inválido") << "[KDE]\nAnimationDurationFactor=abc\n" << 1.0;
    }

    void animationFactor()
    {
        QFETCH(QString, content);
        QFETCH(double, expected);
        QTemporaryDir dir;
        const QString path = dir.filePath("kdeglobals");
        QFile f(path);
        QVERIFY(f.open(QIODevice::WriteOnly));
        f.write(content.toUtf8());
        f.close();
        QCOMPARE(SystemPreferences::animationFactor(path), expected);
    }

    void missingFileMeansNormal()
    {
        QCOMPARE(SystemPreferences::animationFactor("/caminho/que/nao/existe"), 1.0);
    }
};

QTEST_GUILESS_MAIN(TestNative)
#include "tst_native.moc"
