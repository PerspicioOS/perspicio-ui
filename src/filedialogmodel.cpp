// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
#include "filedialogmodel.h"

#include <QDir>
#include <QFileInfo>
#include <QLocale>
#include <QPromise>
#include <QStandardPaths>
#include <QThreadPool>
#include <QUrl>

#include <memory>

using namespace Qt::StringLiterals;
using namespace Perspicio;

namespace {
// Fila própria: uma pasta travada (pendrive lento, rede caída) nunca ocupa a fila global do
// app. As linhas de execução terminam sozinhas depois de 10 s paradas.
QThreadPool *listingPool()
{
    static QThreadPool *pool = [] {
        auto *p = new QThreadPool;
        p->setMaxThreadCount(2);
        p->setExpiryTimeout(10000);
        return p;
    }();
    return pool;
}

template <typename T, typename F>
QFuture<T> runInPool(F work)
{
    auto promise = std::make_shared<QPromise<T>>();
    QFuture<T> future = promise->future();
    promise->start();
    listingPool()->start([promise, work = std::move(work)]() mutable {
        if (!promise->isCanceled())
            promise->addResult(work(*promise));
        promise->finish();
    });
    return future;
}

const QStringList &imageSuffixes()
{
    static const QStringList s{u"png"_s, u"jpg"_s, u"jpeg"_s, u"webp"_s, u"gif"_s, u"bmp"_s,
                               u"svg"_s, u"tif"_s, u"tiff"_s, u"heic"_s, u"avif"_s};
    return s;
}
}

PFileDialogModel::PFileDialogModel(QObject *parent)
    : QAbstractListModel(parent)
{
    connect(&m_readWatcher, &QFutureWatcherBase::finished, this, &PFileDialogModel::onReadFinished);
    connect(&m_placesWatcher, &QFutureWatcherBase::finished, this, &PFileDialogModel::onPlacesFinished);
    connect(&m_checkWatcher, &QFutureWatcherBase::finished, this, &PFileDialogModel::onCheckFinished);
}

PFileDialogModel::~PFileDialogModel()
{
    // A leitura em andamento para no próximo ponto de verificação; o resultado é descartado
    m_readWatcher.cancel();
    m_placesWatcher.cancel();
    m_checkWatcher.cancel();
}

int PFileDialogModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : int(m_rows.size());
}

QVariant PFileDialogModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= int(m_rows.size()))
        return {};
    const FileListing::Entry &e = m_all.at(m_rows[index.row()]);
    switch (role) {
    case NameRole:
    case Qt::DisplayRole:
        return e.name;
    case PathRole:
        return pathFor(e.name);
    case IsDirRole:
        return e.dir;
    case SizeTextRole:
        return e.dir ? QString() : QLocale().formattedDataSize(e.size, 1, QLocale::DataSizeTraditionalFormat);
    case SelectedRole:
        return bool(m_selected[index.row()]);
    case IconRole:
        return iconFor(e);
    }
    return {};
}

QHash<int, QByteArray> PFileDialogModel::roleNames() const
{
    return {{NameRole, "name"}, {PathRole, "path"}, {IsDirRole, "isDir"},
            {SizeTextRole, "sizeText"}, {SelectedRole, "selected"}, {IconRole, "iconName"}};
}

void PFileDialogModel::setFolder(const QString &folder)
{
    // Aceita caminho ou endereço file:. Caminho inexistente cai na pasta pessoal.
    const QString local = folder.startsWith("file:"_L1) ? QUrl(folder).toLocalFile() : folder;
    QString path = QDir::cleanPath(QFileInfo(local.isEmpty() ? QDir::homePath() : local).absoluteFilePath());
    if (path != m_folder) {
        m_folder = path;
        emit folderChanged();
    }
    reload();
}

QString PFileDialogModel::displayFolder() const
{
    const QString home = QDir::homePath();
    if (m_folder == home)
        return u"~"_s;
    return m_folder.startsWith(home + u'/') ? u'~' + m_folder.mid(home.size()) : m_folder;
}

void PFileDialogModel::up()
{
    if (canGoUp())
        setFolder(QFileInfo(m_folder).path());
}

void PFileDialogModel::reload()
{
    if (m_folder.isEmpty())
        return;
    startRead();
}

// 0.1.4: ao começar uma leitura, a lista, a seleção e "readable" da pasta anterior deixam de
// valer na hora. Antes, eles continuavam disponíveis até a leitura nova terminar, e o diálogo
// podia confirmar um arquivo da pasta anterior com o caminho da pasta nova.
void PFileDialogModel::invalidate()
{
    const bool hadRows = !m_all.isEmpty() || !m_rows.empty();
    const bool hadSelection = m_selectedCount > 0;
    if (hadRows)
        beginResetModel();
    m_all.clear();
    m_rows.clear();
    m_selected.clear();
    m_selectedCount = 0;
    m_anchor = -1;
    m_loadedFolder.clear();
    if (hadRows) {
        endResetModel();
        emit countChanged();
    }
    if (hadRows || hadSelection)
        emit selectionChanged();
    setReadable(false);
}

void PFileDialogModel::startRead()
{
    m_readWatcher.cancel();                      // a leitura anterior para cedo e é descartada
    const quint64 generation = ++m_readGeneration;
    m_readingFolder = m_folder;
    cancelCheck();                               // uma consulta de nome da pasta anterior não vale mais
    invalidate();
    emit readGenerationChanged();
    setLoading(true);
    const QString folder = m_folder;
    m_readWatcher.setFuture(runInPool<ReadResult>([folder, generation](QPromise<ReadResult> &p) {
        return ReadResult{generation, folder, FileListing::read(folder, [&p] { return p.isCanceled(); })};
    }));
}

void PFileDialogModel::onReadFinished()
{
    const QFuture<ReadResult> f = m_readWatcher.future();
    if (f.isCanceled() || f.resultCount() == 0)
        return;
    ReadResult result = f.result();
    // Só a leitura mais recente, da pasta atual, entra no modelo
    if (result.data.canceled || result.generation != m_readGeneration || result.folder != m_folder)
        return;
    beginResetModel();
    m_all = std::move(result.data.entries);
    m_anchor = -1;
    rebuildRows();
    endResetModel();
    m_loadedFolder = result.folder;
    setReadable(result.data.readable);
    emit countChanged();
    emit selectionChanged();
    setLoading(false);
}

int PFileDialogModel::checkName(const QString &name)
{
    m_checkWatcher.cancel();
    const int request = ++m_checkRequest;
    const QString n = name.trimmed();
    if (!isValidName(n) || m_folder.isEmpty()) {
        setChecking(false);
        return request;                          // nada a consultar: nenhuma resposta
    }
    // O que já se sabe pela listagem (sem tocar no disco); o disco confirma o resto
    const bool listed = m_loadedFolder == m_folder && containsName(n);
    const bool listedDir = m_loadedFolder == m_folder && isFolderName(n);
    const QString path = pathFor(n);
    const quint64 generation = m_readGeneration;
    setChecking(true);
    m_checkWatcher.setFuture(runInPool<CheckResult>([=](QPromise<CheckResult> &) {
        const FileListing::PathInfo info = FileListing::inspect(path);
        // O disco decide o tipo; a listagem só completa se o disco não responder pelo nome
        return CheckResult{request, generation, n, listed || info.exists, info.exists ? info.dir : listedDir};
    }));
    return request;
}

void PFileDialogModel::cancelCheck()
{
    m_checkWatcher.cancel();
    ++m_checkRequest;                            // qualquer resposta em andamento fica sem valor
    setChecking(false);
}

void PFileDialogModel::onCheckFinished()
{
    const QFuture<CheckResult> f = m_checkWatcher.future();
    if (f.isCanceled() || f.resultCount() == 0)
        return;
    const CheckResult r = f.result();
    if (r.request != m_checkRequest || r.generation != m_readGeneration)
        return;                                  // substituída, cancelada ou de outra leitura
    setChecking(false);
    emit nameChecked(r.request, r.name, r.exists, r.dir);
}

void PFileDialogModel::setChecking(bool v)
{
    if (v == m_checking)
        return;
    m_checking = v;
    emit checkingChanged();
}

void PFileDialogModel::setReadable(bool v)
{
    if (v == m_readable)
        return;
    m_readable = v;
    emit readableChanged();
}

void PFileDialogModel::reloadPlaces()
{
    m_placesWatcher.cancel();
    const QString home = QDir::homePath();
    const QString downloads = QStandardPaths::writableLocation(QStandardPaths::DownloadLocation);
    m_placesWatcher.setFuture(runInPool<PlacesResult>([home, downloads](QPromise<PlacesResult> &) {
        return PlacesResult{FileListing::places(home, downloads)};
    }));
}

void PFileDialogModel::onPlacesFinished()
{
    const QFuture<PlacesResult> f = m_placesWatcher.future();
    if (f.isCanceled() || f.resultCount() == 0)
        return;
    QVariantList list;
    for (const FileListing::Place &p : f.result().places)
        list.append(QVariantMap{{u"name"_s, p.name}, {u"path"_s, p.path}, {u"kind"_s, p.kind}});
    if (list != m_places) {
        m_places = list;
        emit placesChanged();
    }
}

void PFileDialogModel::setLoading(bool v)
{
    if (v == m_loading)
        return;
    m_loading = v;
    emit loadingChanged();
}

bool PFileDialogModel::passes(const FileListing::Entry &e) const
{
    if (e.hidden && !m_showHidden)
        return false;
    if (e.dir)
        return true;
    if (m_foldersOnly)
        return false;
    if (m_regexes.isEmpty())
        return true;
    for (const QRegularExpression &re : m_regexes)
        if (re.match(e.name).hasMatch())
            return true;
    return false;
}

void PFileDialogModel::rebuildRows()
{
    m_rows.clear();
    m_rows.reserve(m_all.size());
    for (int i = 0; i < int(m_all.size()); ++i)
        if (passes(m_all.at(i)))
            m_rows.push_back(i);
    m_selected.assign(m_rows.size(), 0);
    m_selectedCount = 0;
}

void PFileDialogModel::setPatterns(const QStringList &patterns)
{
    QStringList clean;
    for (const QString &p : patterns) {
        const QString t = p.trimmed();
        if (!t.isEmpty() && t != "*"_L1 && t != "*.*"_L1)
            clean.append(t);
    }
    if (clean == m_patterns)
        return;
    m_patterns = clean;
    m_regexes.clear();
    for (const QString &p : std::as_const(m_patterns))
        m_regexes.append(QRegularExpression(QRegularExpression::wildcardToRegularExpression(p),
                                            QRegularExpression::CaseInsensitiveOption));
    beginResetModel();
    rebuildRows();
    endResetModel();
    emit patternsChanged();
    emit countChanged();
    emit selectionChanged();
}

void PFileDialogModel::setShowHidden(bool v)
{
    if (v == m_showHidden)
        return;
    m_showHidden = v;
    beginResetModel();
    rebuildRows();
    endResetModel();
    emit showHiddenChanged();
    emit countChanged();
    emit selectionChanged();
}

void PFileDialogModel::setFoldersOnly(bool v)
{
    if (v == m_foldersOnly)
        return;
    m_foldersOnly = v;
    beginResetModel();
    rebuildRows();
    endResetModel();
    emit foldersOnlyChanged();
    emit countChanged();
    emit selectionChanged();
}

QVariantMap PFileDialogModel::get(int row) const
{
    if (row < 0 || row >= int(m_rows.size()))
        return {};
    const FileListing::Entry &e = m_all.at(m_rows[row]);
    return {{u"name"_s, e.name}, {u"path"_s, pathFor(e.name)}, {u"dir"_s, e.dir},
            {u"sizeText"_s, data(index(row), SizeTextRole)}, {u"selected"_s, bool(m_selected[row])}};
}

QString PFileDialogModel::pathFor(const QString &name) const
{
    return m_folder == u'/' ? u'/' + name : m_folder + u'/' + name;
}

bool PFileDialogModel::containsName(const QString &name) const
{
    return std::any_of(m_all.cbegin(), m_all.cend(), [&](const FileListing::Entry &e) { return e.name == name; });
}

bool PFileDialogModel::fileExists(const QString &name) const
{
    if (!isValidName(name) || m_folder.isEmpty())
        return false;
    // A listagem só vale se for da pasta atual (durante a leitura ela está vazia)
    if (m_loadedFolder == m_folder && containsName(name))
        return true;
    const QFileInfo info(pathFor(name));
    return info.exists() || info.isSymLink();      // inclui links quebrados: também seriam substituídos
}

bool PFileDialogModel::isFolderName(const QString &name) const
{
    return std::any_of(m_all.cbegin(), m_all.cend(), [&](const FileListing::Entry &e) { return e.dir && e.name == name; });
}

int PFileDialogModel::rowOfName(const QString &name) const
{
    for (int r = 0; r < int(m_rows.size()); ++r)
        if (m_all.at(m_rows[r]).name == name)
            return r;
    return -1;
}

int PFileDialogModel::rowStartingWith(const QString &prefix, int from) const
{
    const int n = int(m_rows.size());
    if (prefix.isEmpty() || n == 0)
        return -1;
    for (int k = 0; k < n; ++k) {
        const int r = ((from < 0 ? 0 : from) + k) % n;
        if (m_all.at(m_rows[r]).name.startsWith(prefix, Qt::CaseInsensitive))
            return r;
    }
    return -1;
}

int PFileDialogModel::selectedFileCount() const
{
    int n = 0;
    for (int r = 0; r < int(m_rows.size()); ++r)
        if (m_selected[r] && !m_all.at(m_rows[r]).dir)
            ++n;
    return n;
}

void PFileDialogModel::emitSelectionRows()
{
    if (!m_rows.empty())
        emit dataChanged(index(0), index(int(m_rows.size()) - 1), {SelectedRole});
    m_selectedCount = int(std::count(m_selected.cbegin(), m_selected.cend(), 1));
    emit selectionChanged();
}

void PFileDialogModel::select(int row, int mode)
{
    const int n = int(m_rows.size());
    if (row < 0 || row >= n)
        return;
    if (mode == Toggle) {
        m_selected[row] = !m_selected[row];
        m_anchor = row;
        emit dataChanged(index(row), index(row), {SelectedRole});
        m_selectedCount += m_selected[row] ? 1 : -1;
        emit selectionChanged();
        return;
    }
    std::fill(m_selected.begin(), m_selected.end(), 0);
    if (mode == Extend && m_anchor >= 0 && m_anchor < n) {
        for (int r = std::min(m_anchor, row); r <= std::max(m_anchor, row); ++r)
            m_selected[r] = 1;
    } else {
        m_selected[row] = 1;
        m_anchor = row;
    }
    emitSelectionRows();
}

void PFileDialogModel::selectAll(bool filesOnly)
{
    for (int r = 0; r < int(m_rows.size()); ++r)
        m_selected[r] = !filesOnly || !m_all.at(m_rows[r]).dir;
    emitSelectionRows();
}

void PFileDialogModel::clearSelection()
{
    if (m_selectedCount == 0)
        return;
    std::fill(m_selected.begin(), m_selected.end(), 0);
    m_anchor = -1;
    emitSelectionRows();
}

QStringList PFileDialogModel::selectedPaths(bool filesOnly) const
{
    QStringList out;
    for (int r = 0; r < int(m_rows.size()); ++r) {
        if (!m_selected[r])
            continue;
        const FileListing::Entry &e = m_all.at(m_rows[r]);
        if (filesOnly && e.dir)
            continue;
        out.append(pathFor(e.name));
    }
    return out;
}

bool PFileDialogModel::isValidName(const QString &name)
{
    const QString n = name.trimmed();
    return !n.isEmpty() && n != "."_L1 && n != ".."_L1 && !n.contains(u'/') && !n.contains(QChar(0));
}

QString PFileDialogModel::completeName(const QString &name, const QString &defaultSuffix) const
{
    const QString n = name.trimmed();
    if (n.isEmpty() || isFolderName(n))
        return n;
    const int dot = n.lastIndexOf(u'.');
    if (dot > 0 && dot < n.size() - 1)
        return n;                                  // já tem extensão
    QString suffix = defaultSuffix.trimmed();
    if (suffix.startsWith(u'.'))
        suffix.remove(0, 1);
    if (suffix.isEmpty() && !m_patterns.isEmpty()) {
        static const QRegularExpression simple(u"^\\*\\.([A-Za-z0-9_+-]+)$"_s);
        const auto m = simple.match(m_patterns.first());
        if (m.hasMatch())
            suffix = m.captured(1);
    }
    if (suffix.isEmpty())
        return n;
    return (n.endsWith(u'.') ? n : n + u'.') + suffix;
}

QVariantMap PFileDialogModel::parseNameFilter(const QString &filter)
{
    const QString f = filter.trimmed();
    static const QRegularExpression withLabel(u"^(.*?)\\s*\\(([^()]*)\\)\\s*$"_s);
    QString label = f;
    QString list = f;
    if (const auto m = withLabel.match(f); m.hasMatch()) {
        label = m.captured(1).trimmed();
        list = m.captured(2);
        if (label.isEmpty())
            label = list.trimmed();
    }
    QStringList patterns;
    for (const QString &p : list.split(u' ', Qt::SkipEmptyParts))
        patterns.append(p);
    return {{u"label"_s, label}, {u"patterns"_s, patterns}};
}

QString PFileDialogModel::iconFor(const FileListing::Entry &e) const
{
    if (e.dir)
        return u"folder"_s;
    const QString suffix = QFileInfo(e.name).suffix().toLower();
    if (suffix == "appimage"_L1)
        return u"appimage"_s;
    if (imageSuffixes().contains(suffix))
        return u"image"_s;
    return u"document"_s;
}
