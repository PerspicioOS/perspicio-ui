// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
// Testes da parte em C++ do PFileDialog: leitura de pastas, modelo, filtros, seleção, nomes ao
// salvar, ícones e, principalmente, que pastas enormes e discos lentos não travam a interface.
#include <QDir>
#include <QElapsedTimer>
#include <QFile>
#include <QGuiApplication>
#include <QSignalSpy>
#include <QTemporaryDir>
#include <QTest>
#include <QTimer>

#include <sys/stat.h>
#include <unistd.h>

#include "filedialogmodel.h"
#include "filelisting.h"
#include "iconprovider.h"

using namespace Perspicio;

namespace {
void touch(const QString &path, int bytes = 0)
{
    QFile f(path);
    QVERIFY(f.open(QIODevice::WriteOnly));
    f.write(QByteArray(bytes, 'x'));
}
int threadCount()
{
    return int(QDir(QStringLiteral("/proc/self/task")).entryList(QDir::Dirs | QDir::NoDotAndDotDot).size());
}
QStringList names(const PFileDialogModel &m)
{
    QStringList out;
    for (int r = 0; r < m.rowCount(); ++r)
        out << m.get(r).value(QStringLiteral("name")).toString();
    return out;
}
}

class TestFileDialog : public QObject
{
    Q_OBJECT

    QTemporaryDir m_dir;
    QString m_root;

private slots:
    void initTestCase()
    {
        QVERIFY(m_dir.isValid());
        m_root = m_dir.path();
        QDir d(m_root);
        for (const char *sub : {"Projetos", "fotos", "Arquivos 10", "Arquivos 2", ".oculta"})
            QVERIFY(d.mkdir(QString::fromLatin1(sub)));
        touch(m_root + "/Foto 10.png", 10);
        touch(m_root + "/foto 2.PNG", 20);
        touch(m_root + "/Notas.txt", 3000);
        touch(m_root + "/relatório.pdf", 1);
        touch(m_root + "/.config");
        touch(m_root + "/App.AppImage");
        QVERIFY(::mkfifo(QFile::encodeName(m_root + "/fila").constData(), 0600) == 0);       // especial
        QVERIFY(QFile::link(m_root + "/nao-existe", m_root + "/link-quebrado"));              // quebrado
    }

    void cleanup() { FileListing::testReadDelayMs = 0; FileListing::testInspectDelayMs = 0; }

    // ---------- Leitura ----------
    void readSortsFoldersFirstNaturally()
    {
        const FileListing::Folder f = FileListing::read(m_root);
        QVERIFY(f.readable);
        QStringList order;
        for (const auto &e : f.entries)
            order << e.name;
        QCOMPARE(order, (QStringList{".oculta", "Arquivos 2", "Arquivos 10", "fotos", "Projetos",
                                     ".config", "App.AppImage", "foto 2.PNG", "Foto 10.png", "Notas.txt",
                                     "relatório.pdf"}));
    }

    void readSkipsSpecialFilesAndFlagsHidden()
    {
        const FileListing::Folder f = FileListing::read(m_root);
        for (const auto &e : f.entries) {
            QVERIFY(e.name != "fila");
            QVERIFY(e.name != "link-quebrado");
            QCOMPARE(e.hidden, e.name.startsWith(u'.'));
            if (e.name == "Notas.txt")
                QCOMPARE(e.size, 3000);
        }
    }

    void readMissingFolder()
    {
        const FileListing::Folder f = FileListing::read(m_root + "/nao-existe");
        QVERIFY(!f.readable);
        QVERIFY(f.entries.isEmpty());
    }

    void readUnreadableFolder()
    {
        if (::geteuid() == 0)
            QSKIP("como root toda pasta pode ser lida");
        QTemporaryDir isolated;
        QVERIFY(isolated.isValid());
        const QString locked = isolated.path() + "/trancada";
        QDir().mkdir(locked);
        ::chmod(QFile::encodeName(locked).constData(), 0);
        QVERIFY(!FileListing::read(locked).readable);
        ::chmod(QFile::encodeName(locked).constData(), 0700);
    }

    void readStopsWhenCanceled()
    {
        QTemporaryDir big;
        for (int i = 0; i < 2000; ++i)
            touch(big.path() + QStringLiteral("/f%1").arg(i));
        int calls = 0;
        const FileListing::Folder f = FileListing::read(big.path(), [&] { return ++calls > 2; });
        QVERIFY(f.canceled);
        QVERIFY(f.entries.size() < 2000);
    }

    void externalMounts()
    {
        QVERIFY(FileListing::isExternalMount("/media/ana/PENDRIVE", "/dev/sdb1"));
        QVERIFY(FileListing::isExternalMount("/run/media/ana/HD", "/dev/sdc1"));
        QVERIFY(!FileListing::isExternalMount("/", "/dev/sda2"));
        QVERIFY(!FileListing::isExternalMount("/media/rede", "servidor:/pasta"));
    }

    void placesHaveHomeAndRoot()
    {
        const auto list = FileListing::places(QDir::homePath(), QString());
        QVERIFY(list.size() >= 2);
        QCOMPARE(list.at(0).kind, QStringLiteral("home"));
        QVERIFY(std::any_of(list.cbegin(), list.cend(), [](const auto &p) { return p.kind == "root" && p.path == "/"; }));
    }

    // ---------- Modelo ----------
    void modelLoadsAsynchronously()
    {
        PFileDialogModel m;
        QSignalSpy loading(&m, &PFileDialogModel::loadingChanged);
        m.setFolder(m_root);
        QVERIFY(m.loading());
        QTRY_VERIFY(!m.loading());
        QCOMPARE(names(m), (QStringList{"Arquivos 2", "Arquivos 10", "fotos", "Projetos", "App.AppImage",
                                        "foto 2.PNG", "Foto 10.png", "Notas.txt", "relatório.pdf"}));
        QCOMPARE(m.totalCount(), 11);
        QCOMPARE(m.displayFolder(), m_root.startsWith(QDir::homePath() + '/') ? '~' + m_root.mid(QDir::homePath().size()) : m_root);
    }

    void modelFiltersInMemory()
    {
        PFileDialogModel m;
        m.setFolder(m_root);
        QTRY_VERIFY(!m.loading());
        m.setPatterns({"*.png"});                          // sem diferenciar maiúsculas
        QCOMPARE(names(m), (QStringList{"Arquivos 2", "Arquivos 10", "fotos", "Projetos", "foto 2.PNG", "Foto 10.png"}));
        QVERIFY(!m.loading());                             // não leu o disco de novo
        m.setPatterns({"*"});
        QCOMPARE(m.count(), 9);
        m.setShowHidden(true);
        QCOMPARE(m.count(), 11);
        m.setFoldersOnly(true);
        QCOMPARE(names(m), (QStringList{".oculta", "Arquivos 2", "Arquivos 10", "fotos", "Projetos"}));
    }

    void modelSelection()
    {
        PFileDialogModel m;
        m.setFolder(m_root);
        QTRY_VERIFY(!m.loading());
        const int png = m.rowOfName("foto 2.PNG"), txt = m.rowOfName("Notas.txt"), dir = m.rowOfName("fotos");
        m.select(png);
        QCOMPARE(m.selectedCount(), 1);
        m.select(txt, PFileDialogModel::Toggle);
        QCOMPARE(m.selectedPaths(true), (QStringList{m_root + "/foto 2.PNG", m_root + "/Notas.txt"}));
        m.select(dir, PFileDialogModel::Toggle);
        QCOMPARE(m.selectedCount(), 3);
        QCOMPARE(m.selectedFileCount(), 2);
        QCOMPARE(m.selectedPaths(true).size(), 2);         // pastas ficam fora quando só arquivos
        m.select(png);                                     // substitui
        m.select(txt, PFileDialogModel::Extend);           // intervalo
        QCOMPARE(m.selectedCount(), txt - png + 1);
        m.selectAll(true);
        QCOMPARE(m.selectedCount(), 5);
        m.clearSelection();
        QCOMPARE(m.selectedCount(), 0);
        m.select(png);
        m.setPatterns({"*.txt"});                          // filtro novo limpa a seleção
        QCOMPARE(m.selectedCount(), 0);
    }

    void modelHelpers()
    {
        PFileDialogModel m;
        m.setFolder(m_root);
        QTRY_VERIFY(!m.loading());
        QVERIFY(m.containsName("Notas.txt"));
        QVERIFY(m.containsName(".config"));                // mesmo oculto
        QVERIFY(m.isFolderName("Projetos"));
        QVERIFY(!m.isFolderName("Notas.txt"));
        QCOMPARE(m.rowStartingWith("not", 0), m.rowOfName("Notas.txt"));
        QCOMPARE(m.rowStartingWith("ARQ", m.rowOfName("Arquivos 2") + 1), m.rowOfName("Arquivos 10"));
        QCOMPARE(m.pathFor("x"), m_root + "/x");
        m.setFolder("/");
        QCOMPARE(m.pathFor("etc"), QStringLiteral("/etc"));
        QVERIFY(!m.canGoUp());
        m.setFolder(QStringLiteral("file://") + m_root);   // aceita endereço file:
        QCOMPARE(m.folder(), m_root);
        m.setFolder(m_root + "/nao-existe");               // pasta que sumiu: mostra a mensagem
        QTRY_VERIFY(!m.loading());
        QVERIFY(!m.readable());
        QCOMPARE(m.count(), 0);
    }

    void saveNames()
    {
        QVERIFY(PFileDialogModel::isValidName("a.txt"));
        QVERIFY(!PFileDialogModel::isValidName(""));
        QVERIFY(!PFileDialogModel::isValidName("  "));
        QVERIFY(!PFileDialogModel::isValidName(".."));
        QVERIFY(!PFileDialogModel::isValidName("a/b"));
        PFileDialogModel m;
        m.setFolder(m_root);
        QTRY_VERIFY(!m.loading());
        QCOMPARE(m.completeName("carta", "odt"), QStringLiteral("carta.odt"));
        QCOMPARE(m.completeName("carta", ".odt"), QStringLiteral("carta.odt"));
        QCOMPARE(m.completeName("carta.txt", "odt"), QStringLiteral("carta.txt"));
        QCOMPARE(m.completeName("Projetos", "odt"), QStringLiteral("Projetos"));      // pasta existente
        m.setPatterns({"*.png", "*.jpg"});
        QCOMPARE(m.completeName("foto", QString()), QStringLiteral("foto.png"));
        m.setPatterns({"*"});
        QCOMPARE(m.completeName("foto", QString()), QStringLiteral("foto"));
    }

    void parseFilters()
    {
        auto f = PFileDialogModel::parseNameFilter("Imagens (*.png *.jpg)");
        QCOMPARE(f.value("label").toString(), QStringLiteral("Imagens"));
        QCOMPARE(f.value("patterns").toStringList(), (QStringList{"*.png", "*.jpg"}));
        f = PFileDialogModel::parseNameFilter("*.txt");
        QCOMPARE(f.value("label").toString(), QStringLiteral("*.txt"));
        QCOMPARE(f.value("patterns").toStringList(), QStringList{"*.txt"});
        f = PFileDialogModel::parseNameFilter("Todos os arquivos (*)");
        QCOMPARE(f.value("patterns").toStringList(), QStringList{"*"});
    }

    // ---------- Desempenho e interface sem travar ----------
    void slowDeviceDoesNotBlock()
    {
        FileListing::testReadDelayMs = 1200;               // disco lento simulado
        PFileDialogModel m;
        QElapsedTimer t;
        t.start();
        m.setFolder(m_root);
        QVERIFY2(t.elapsed() < 100, "setFolder não pode esperar o disco");
        // a linha da interface continua respondendo enquanto a pasta é lida
        int ticks = 0;
        QTimer timer;
        connect(&timer, &QTimer::timeout, [&] { ++ticks; });
        timer.start(20);
        QTRY_VERIFY_WITH_TIMEOUT(!m.loading(), 5000);
        QVERIFY2(ticks >= 30, qPrintable(QStringLiteral("ticks: %1").arg(ticks)));
        QCOMPARE(m.count(), 9);
    }

    void navigatingAwayDiscardsOldRead()
    {
        QTemporaryDir other;
        touch(other.path() + "/so-aqui.txt");
        FileListing::testReadDelayMs = 600;
        PFileDialogModel m;
        m.setFolder(m_root);                               // lenta
        QTest::qWait(50);
        m.setFolder(other.path());                         // o usuário já foi para outra pasta
        QTRY_VERIFY_WITH_TIMEOUT(!m.loading(), 5000);
        QTest::qWait(900);                                 // a leitura antiga terminou e foi ignorada
        QCOMPARE(names(m), QStringList{"so-aqui.txt"});
        QCOMPARE(m.folder(), other.path());
    }

    void largeFolderStaysResponsive()
    {
        QTemporaryDir big;
        const int n = 20000;
        for (int i = 0; i < n; ++i)
            touch(big.path() + QStringLiteral("/arquivo %1.txt").arg(i));
        PFileDialogModel m;
        QElapsedTimer t;
        t.start();
        m.setFolder(big.path());
        QVERIFY(t.elapsed() < 100);
        qint64 worstGap = 0, last = t.elapsed();
        QTimer timer;
        connect(&timer, &QTimer::timeout, [&] {
            worstGap = std::max(worstGap, t.elapsed() - last);
            last = t.elapsed();
        });
        timer.start(5);
        QTRY_VERIFY_WITH_TIMEOUT(!m.loading(), 20000);
        const qint64 total = t.elapsed();
        QCOMPARE(m.count(), n);
        QCOMPARE(m.get(0).value("name").toString(), QStringLiteral("arquivo 0.txt"));
        QCOMPARE(m.get(2).value("name").toString(), QStringLiteral("arquivo 2.txt"));      // natural
        QCOMPARE(m.get(10).value("name").toString(), QStringLiteral("arquivo 10.txt"));
        qInfo("20.000 arquivos: lidos em %lld ms; maior pausa da interface: %lld ms", total, worstGap);
        QVERIFY2(worstGap < 250, qPrintable(QStringLiteral("pausa de %1 ms").arg(worstGap)));
    }

    void noThreadsLeftBehind()
    {
        // As linhas de leitura terminam sozinhas depois de 10 s paradas
        {
            PFileDialogModel m;
            m.setFolder(m_root);
            m.reloadPlaces();
            QTRY_VERIFY(!m.loading());
        }
        const int busy = threadCount();
        QTRY_VERIFY_WITH_TIMEOUT(threadCount() < busy || threadCount() <= 2, 15000);
    }

    // ---------- Condição de corrida durante a leitura (0.1.4) ----------
    // Os resultados da leitura só chegam pela fila de eventos da linha principal; por isso, o
    // que é verificado logo após setFolder(), sem rodar a fila, é sempre o estado "lendo".
    void newReadInvalidatesPreviousFolderImmediately()
    {
        QTemporaryDir other;
        touch(other.path() + "/outro.txt");
        PFileDialogModel m;
        m.setFolder(m_root);
        QTRY_VERIFY(!m.loading());
        m.select(m.rowOfName("Notas.txt"));
        QCOMPARE(m.selectedCount(), 1);
        QVERIFY(m.readable());

        QSignalSpy selection(&m, &PFileDialogModel::selectionChanged);
        QSignalSpy reset(&m, &QAbstractItemModel::modelReset);
        m.setFolder(other.path());
        // nada da pasta anterior continua valendo
        QVERIFY(m.loading());
        QCOMPARE(m.rowCount(), 0);
        QCOMPARE(m.count(), 0);
        QCOMPARE(m.totalCount(), 0);
        QCOMPARE(m.selectedCount(), 0);
        QCOMPARE(m.selectedFileCount(), 0);
        QVERIFY(m.selectedPaths(false).isEmpty());
        QVERIFY(!m.readable());
        QVERIFY(!m.containsName("Notas.txt"));
        QVERIFY(!m.isFolderName("Projetos"));
        QCOMPARE(m.rowOfName("Notas.txt"), -1);
        QVERIFY(m.get(0).isEmpty());
        QVERIFY(selection.count() >= 1);
        QCOMPARE(reset.count(), 1);
        m.select(0);                                       // sem linhas: nada acontece
        m.selectAll(false);
        QCOMPARE(m.selectedCount(), 0);

        QTRY_VERIFY(!m.loading());
        QCOMPARE(names(m), QStringList{"outro.txt"});
        QVERIFY(m.readable());
    }

    void reloadOfSameFolderAlsoInvalidates()
    {
        PFileDialogModel m;
        m.setFolder(m_root);
        QTRY_VERIFY(!m.loading());
        m.select(0);
        m.reload();
        QVERIFY(m.loading());
        QCOMPARE(m.count(), 0);
        QCOMPARE(m.selectedCount(), 0);
        QTRY_VERIFY(!m.loading());
        QCOMPARE(m.count(), 9);
    }

    void rapidNavigationShowsOnlyTheLastFolder()
    {
        QTemporaryDir a, b, c;
        touch(a.path() + "/so-em-a.txt");
        touch(b.path() + "/so-em-b.txt");
        touch(c.path() + "/so-em-c.txt");
        FileListing::testReadDelayMs = 150;
        PFileDialogModel m;
        QStringList seen;
        connect(&m, &QAbstractItemModel::modelReset, [&] { seen += names(m); });
        m.setFolder(a.path());
        m.setFolder(b.path());
        QTest::qWait(30);
        m.setFolder(a.path());                             // volta para A no meio da leitura de B
        m.setFolder(c.path());
        QTRY_VERIFY_WITH_TIMEOUT(!m.loading(), 5000);
        QTest::qWait(400);                                 // leituras antigas terminam e são descartadas
        QCOMPARE(m.folder(), c.path());
        QCOMPARE(names(m), QStringList{"so-em-c.txt"});
        QCOMPARE(seen, QStringList{"so-em-c.txt"});        // nenhuma pasta intermediária apareceu
        QVERIFY(!m.loading());
    }

    void destroyingModelDuringSlowReadIsSafe()
    {
        FileListing::testReadDelayMs = 200;
        {
            PFileDialogModel m;
            m.setFolder(m_root);
            QVERIFY(m.loading());
        }
        QTest::qWait(400);                                 // o resultado chega sem modelo: ignorado
    }

    void fileExistsUsesCurrentFolderRegardlessOfFilters()
    {
        PFileDialogModel m;
        m.setFolder(m_root);
        QTRY_VERIFY(!m.loading());
        m.setPatterns({"*.png"});                          // Notas.txt fica escondido pelo filtro
        QCOMPARE(m.rowOfName("Notas.txt"), -1);
        QVERIFY(m.fileExists("Notas.txt"));
        QVERIFY(m.fileExists(".config"));                  // oculto
        QVERIFY(m.fileExists("Projetos"));                 // pasta com o mesmo nome também conta
        QVERIFY(!m.fileExists("nao-existe.txt"));
        QVERIFY(!m.fileExists("../Notas.txt"));            // nome inválido
        QVERIFY(m.fileExists("link-quebrado"));            // seria substituído
        touch(m_root + "/criado-depois.txt");              // criado depois da leitura
        QVERIFY(m.fileExists("criado-depois.txt"));
        QFile::remove(m_root + "/criado-depois.txt");

        QTemporaryDir other;
        m.setFolder(other.path());                         // durante a leitura da pasta nova
        QVERIFY(m.loading());
        QVERIFY(!m.fileExists("Notas.txt"));               // não usa a listagem da pasta anterior
        QTRY_VERIFY(!m.loading());
        QVERIFY(!m.fileExists("Notas.txt"));
    }

    // ---------- Geração da leitura e consulta de nome fora da linha da interface ----------
    void readGenerationChangesOnEveryRead()
    {
        PFileDialogModel m;
        QSignalSpy gen(&m, &PFileDialogModel::readGenerationChanged);
        m.setFolder(m_root);
        const int g1 = m.readGeneration();
        m.reload();
        const int g2 = m.readGeneration();
        m.setFolder(m_root + "/Projetos");
        const int g3 = m.readGeneration();
        QVERIFY(g1 < g2 && g2 < g3);
        QCOMPARE(gen.count(), 3);
        QTRY_VERIFY(!m.loading());
        QCOMPARE(m.readGeneration(), g3);                  // terminar a leitura não muda o número
    }

    void checkNameAnswersOffTheGuiThread()
    {
        PFileDialogModel m;
        m.setFolder(m_root);
        QTRY_VERIFY(!m.loading());
        m.setPatterns({"*.png"});                          // filtro não interfere
        QSignalSpy answer(&m, &PFileDialogModel::nameChecked);

        auto ask = [&](const QString &name) {
            answer.clear();
            const int id = m.checkName(name);
            QVERIFY(m.checking());
            QTRY_COMPARE(answer.count(), 1);
            QVERIFY(!m.checking());
            QCOMPARE(answer.at(0).at(0).toInt(), id);
            QCOMPARE(answer.at(0).at(1).toString(), name);
        };
        ask("Notas.txt");                                  // escondido pelo filtro
        QVERIFY(answer.at(0).at(2).toBool());
        QVERIFY(!answer.at(0).at(3).toBool());
        ask(".config");                                    // oculto
        QVERIFY(answer.at(0).at(2).toBool());
        ask("Projetos");                                   // pasta
        QVERIFY(answer.at(0).at(2).toBool());
        QVERIFY(answer.at(0).at(3).toBool());
        ask("novo.txt");                                   // não existe
        QVERIFY(!answer.at(0).at(2).toBool());
        touch(m_root + "/depois.txt");                     // criado depois da leitura
        ask("depois.txt");
        QVERIFY(answer.at(0).at(2).toBool());
        QFile::remove(m_root + "/depois.txt");
        QDir().mkdir(m_root + "/pasta-depois");
        ask("pasta-depois");
        QVERIFY(answer.at(0).at(3).toBool());
        QDir().rmdir(m_root + "/pasta-depois");
    }

    void checkNameIgnoresInvalidNames()
    {
        PFileDialogModel m;
        m.setFolder(m_root);
        QTRY_VERIFY(!m.loading());
        QSignalSpy answer(&m, &PFileDialogModel::nameChecked);
        m.checkName("../fora.txt");
        m.checkName("");
        QVERIFY(!m.checking());
        QTest::qWait(100);
        QCOMPARE(answer.count(), 0);
    }

    void slowCheckDoesNotBlock()
    {
        FileListing::testInspectDelayMs = 800;
        PFileDialogModel m;
        m.setFolder(m_root);
        QTRY_VERIFY(!m.loading());
        QSignalSpy answer(&m, &PFileDialogModel::nameChecked);
        QElapsedTimer t;
        t.start();
        m.checkName("Notas.txt");
        QVERIFY2(t.elapsed() < 100, "checkName não pode esperar o disco");
        int ticks = 0;
        QTimer timer;
        connect(&timer, &QTimer::timeout, [&] { ++ticks; });
        timer.start(20);
        QTRY_COMPARE_WITH_TIMEOUT(answer.count(), 1, 5000);
        QVERIFY2(ticks >= 20, qPrintable(QStringLiteral("ticks: %1").arg(ticks)));
    }

    void staleCheckDiscardedOnNavigationAndReload()
    {
        QTemporaryDir other;
        FileListing::testInspectDelayMs = 300;
        PFileDialogModel m;
        m.setFolder(m_root);
        QTRY_VERIFY(!m.loading());
        QSignalSpy answer(&m, &PFileDialogModel::nameChecked);

        m.checkName("Notas.txt");
        m.setFolder(other.path());                         // navegou antes da resposta
        QVERIFY(!m.checking());
        QTest::qWait(600);
        QCOMPARE(answer.count(), 0);

        m.setFolder(m_root);
        QTRY_VERIFY(!m.loading());
        m.checkName("Notas.txt");
        m.reload();                                        // recarregou antes da resposta
        QVERIFY(!m.checking());
        QTest::qWait(600);
        QCOMPARE(answer.count(), 0);
    }

    void newerCheckSupersedesOlder()
    {
        FileListing::testInspectDelayMs = 200;
        PFileDialogModel m;
        m.setFolder(m_root);
        QTRY_VERIFY(!m.loading());
        QSignalSpy answer(&m, &PFileDialogModel::nameChecked);
        m.checkName("Notas.txt");
        const int second = m.checkName("novo.txt");
        QTRY_COMPARE_WITH_TIMEOUT(answer.count(), 1, 3000);
        QTest::qWait(400);
        QCOMPARE(answer.count(), 1);                       // só a última
        QCOMPARE(answer.at(0).at(0).toInt(), second);
        QCOMPARE(answer.at(0).at(1).toString(), QStringLiteral("novo.txt"));
    }

    void canceledCheckNeverAnswers()
    {
        FileListing::testInspectDelayMs = 200;
        PFileDialogModel m;
        m.setFolder(m_root);
        QTRY_VERIFY(!m.loading());
        QSignalSpy answer(&m, &PFileDialogModel::nameChecked);
        QSignalSpy checking(&m, &PFileDialogModel::checkingChanged);
        m.checkName("Notas.txt");
        m.cancelCheck();
        QVERIFY(!m.checking());
        QCOMPARE(checking.count(), 2);
        QTest::qWait(500);
        QCOMPARE(answer.count(), 0);
    }

    void destroyingModelDuringCheckIsSafe()
    {
        FileListing::testInspectDelayMs = 200;
        {
            PFileDialogModel m;
            m.setFolder(m_root);
            QTRY_VERIFY(!m.loading());
            m.checkName("Notas.txt");
        }
        QTest::qWait(400);
    }

    // ---------- Ícones ----------
    void icons()
    {
        PIconProvider p;
        for (const QString &name : PIconProvider::names()) {
            QSize size;
            const QImage img = p.requestImage(name + "/1C1D21", &size, QSize(36, 36));
            QVERIFY2(!img.isNull(), qPrintable(name));
            QCOMPARE(size, QSize(36, 36));
        }
        // cor inválida não entra no SVG
        QVERIFY(!p.requestImage("folder/'><script", nullptr, QSize(18, 18)).isNull());
        QVERIFY(PIconProvider::names().contains("folder"));
    }
};

QTEST_MAIN(TestFileDialog)
#include "tst_filedialog.moc"
