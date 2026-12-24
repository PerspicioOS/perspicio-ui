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

    void cleanup() { FileListing::testReadDelayMs = 0; }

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
