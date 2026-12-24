// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
#include "filelisting.h"

#include <QCoreApplication>
#include <QDirIterator>
#include <QFileInfo>
#include <QStorageInfo>
#include <QThread>

#include <algorithm>

using namespace Qt::StringLiterals;

namespace Perspicio::FileListing {

#ifdef PERSPICIO_UI_TEST_HOOKS
std::atomic<int> testReadDelayMs{0};
std::atomic<int> testInspectDelayMs{0};
#endif

namespace {
QString tr_(const char *s) { return QCoreApplication::translate("PFileDialog", s); }
}

namespace {
// Ordem natural da PStore 0.1.4, igual em qualquer idioma do sistema: números pelo valor
// ("2" antes de "10"), letras sem diferenciar maiúsculas
int naturalCompare(const QString &a, const QString &b)
{
    qsizetype i = 0, j = 0;
    while (i < a.size() && j < b.size()) {
        if (a.at(i).isDigit() && b.at(j).isDigit()) {
            qsizetype ei = i, ej = j;
            while (ei < a.size() && a.at(ei).isDigit())
                ++ei;
            while (ej < b.size() && b.at(ej).isDigit())
                ++ej;
            // Sem converter (números longos): zeros à esquerda fora, depois tamanho, depois dígitos
            QStringView na = QStringView(a).mid(i, ei - i), nb = QStringView(b).mid(j, ej - j);
            while (na.size() > 1 && na.front() == u'0')
                na = na.mid(1);
            while (nb.size() > 1 && nb.front() == u'0')
                nb = nb.mid(1);
            if (na.size() != nb.size())
                return na.size() < nb.size() ? -1 : 1;
            if (const int c = na.compare(nb); c != 0)
                return c;
            i = ei;
            j = ej;
            continue;
        }
        const QChar ca = a.at(i).toCaseFolded(), cb = b.at(j).toCaseFolded();
        if (ca != cb) {
            // Letras e números ASCII: a ordem do código já é a do idioma (atalho rápido)
            if (ca.unicode() < 128 && cb.unicode() < 128 && ca.isLetterOrNumber() && cb.isLetterOrNumber())
                return ca.unicode() < cb.unicode() ? -1 : 1;
            return QString(ca).localeAwareCompare(QString(cb)) < 0 ? -1 : 1;
        }
        ++i;
        ++j;
    }
    return (a.size() - i) < (b.size() - j) ? -1 : (a.size() - i) > (b.size() - j) ? 1 : a.compare(b);
}
}

void sortNatural(QList<Entry> &entries)
{
    std::sort(entries.begin(), entries.end(), [](const Entry &a, const Entry &b) {
        if (a.dir != b.dir)
            return a.dir;
        return naturalCompare(a.name, b.name) < 0;
    });
}

Folder read(const QString &folder, const std::function<bool()> &isCanceled)
{
    Folder result;
#ifdef PERSPICIO_UI_TEST_HOOKS
    if (const int delay = testReadDelayMs.load(); delay > 0)
        QThread::msleep(delay);
#endif

    const QFileInfo info(folder);
    result.readable = info.isDir() && info.isReadable() && info.isExecutable();
    if (!result.readable)
        return result;

    QDirIterator it(folder, QDir::AllEntries | QDir::NoDotAndDotDot | QDir::Hidden | QDir::System);
    int n = 0;
    while (it.hasNext()) {
        if ((++n & 255) == 0 && isCanceled && isCanceled()) {
            result.canceled = true;
            return result;
        }
        const QFileInfo fi = it.nextFileInfo();
        const bool isDir = fi.isDir();
        if (!isDir && !fi.isFile())
            continue;                              // dispositivos, sockets, links quebrados
        const QString name = fi.fileName();
        result.entries.append({name, isDir, name.startsWith(u'.'), isDir ? 0 : fi.size()});
    }
    if (isCanceled && isCanceled()) {
        result.canceled = true;
        return result;
    }
    sortNatural(result.entries);
    return result;
}

PathInfo inspect(const QString &path)
{
#ifdef PERSPICIO_UI_TEST_HOOKS
    if (const int delay = testInspectDelayMs.load(); delay > 0)
        QThread::msleep(delay);
#endif
    const QFileInfo info(path);
    return {info.exists() || info.isSymLink(), info.isDir()};
}

bool isExternalMount(const QString &mountPoint, const QString &device)
{
    return (mountPoint.startsWith("/media/"_L1) || mountPoint.startsWith("/run/media/"_L1)
            || mountPoint.startsWith("/mnt/"_L1))
        && device.startsWith("/dev/"_L1);
}

QList<Place> places(const QString &home, const QString &downloads)
{
    QList<Place> list{{tr_("Pasta pessoal"), home, u"home"_s}};
    if (!downloads.isEmpty() && downloads != home && QFileInfo(downloads).isDir())
        list.append({tr_("Downloads"), downloads, u"downloads"_s});
    list.append({tr_("Sistema de arquivos"), u"/"_s, u"root"_s});
    QList<Place> devices;
    for (const QStorageInfo &s : QStorageInfo::mountedVolumes()) {
        if (!s.isValid() || !s.isReady() || !isExternalMount(s.rootPath(), QString::fromUtf8(s.device())))
            continue;
        QString name = s.name();
        if (name.isEmpty())
            name = QFileInfo(s.rootPath()).fileName();
        devices.append({name, s.rootPath(), u"device"_s});
    }
    std::sort(devices.begin(), devices.end(), [](const Place &a, const Place &b) {
        return a.name.localeAwareCompare(b.name) < 0;
    });
    return list + devices;
}

} // namespace Perspicio::FileListing
