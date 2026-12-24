// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
#pragma once

#include "filelisting.h"

#include <QAbstractListModel>
#include <QFutureWatcher>
#include <QRegularExpression>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

// Modelo de pastas e arquivos do PFileDialog (uso interno da Perspicio.UI; os apps usam o
// PFileDialog). A leitura das pastas e da lista de dispositivos acontece fora da linha da
// interface, numa fila própria de no máximo duas linhas de execução que se encerram sozinhas
// quando ficam paradas: nada fica rodando em segundo plano depois que a janelinha fecha.
// Filtros, arquivos ocultos e "só pastas" são aplicados em memória, sem ler o disco de novo.
class PFileDialogModel : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(QString folder READ folder WRITE setFolder NOTIFY folderChanged)
    Q_PROPERTY(QString displayFolder READ displayFolder NOTIFY folderChanged)
    Q_PROPERTY(bool canGoUp READ canGoUp NOTIFY folderChanged)
    Q_PROPERTY(bool loading READ loading NOTIFY loadingChanged)
    // Verdadeiro quando a pasta atual já foi lida com sucesso (falso durante a leitura)
    Q_PROPERTY(bool readable READ readable NOTIFY readableChanged)
    Q_PROPERTY(int count READ count NOTIFY countChanged)
    Q_PROPERTY(int totalCount READ totalCount NOTIFY countChanged)          // antes dos filtros
    Q_PROPERTY(QStringList patterns READ patterns WRITE setPatterns NOTIFY patternsChanged)
    Q_PROPERTY(bool showHidden READ showHidden WRITE setShowHidden NOTIFY showHiddenChanged)
    Q_PROPERTY(bool foldersOnly READ foldersOnly WRITE setFoldersOnly NOTIFY foldersOnlyChanged)
    Q_PROPERTY(QVariantList places READ places NOTIFY placesChanged)        // name, path, kind
    Q_PROPERTY(int selectedCount READ selectedCount NOTIFY selectionChanged)
    Q_PROPERTY(int selectedFileCount READ selectedFileCount NOTIFY selectionChanged)
    // Número da leitura atual: muda a cada troca de pasta ou recarga. Respostas e confirmações
    // ligadas a uma leitura antiga não valem mais (0.1.4)
    Q_PROPERTY(int readGeneration READ readGeneration NOTIFY readGenerationChanged)
    // Consultando o disco para saber se um nome já existe (checkName)
    Q_PROPERTY(bool checking READ checking NOTIFY checkingChanged)

public:
    enum Roles { NameRole = Qt::UserRole + 1, PathRole, IsDirRole, SizeTextRole, SelectedRole, IconRole };
    Q_ENUM(Roles)
    enum SelectMode { Replace, Toggle, Extend };
    Q_ENUM(SelectMode)

    explicit PFileDialogModel(QObject *parent = nullptr);
    ~PFileDialogModel() override;

    int rowCount(const QModelIndex &parent = {}) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    QString folder() const { return m_folder; }
    void setFolder(const QString &folder);
    QString displayFolder() const;
    bool canGoUp() const { return !m_folder.isEmpty() && m_folder != u'/'; }
    bool loading() const { return m_loading; }
    bool readable() const { return m_readable; }
    int count() const { return int(m_rows.size()); }
    int totalCount() const { return int(m_all.size()); }
    QStringList patterns() const { return m_patterns; }
    void setPatterns(const QStringList &patterns);
    bool showHidden() const { return m_showHidden; }
    void setShowHidden(bool v);
    bool foldersOnly() const { return m_foldersOnly; }
    void setFoldersOnly(bool v);
    QVariantList places() const { return m_places; }
    int selectedCount() const { return m_selectedCount; }
    int selectedFileCount() const;
    int readGeneration() const { return int(m_readGeneration); }
    bool checking() const { return m_checking; }

    Q_INVOKABLE void up();
    Q_INVOKABLE void reload();
    Q_INVOKABLE void reloadPlaces();                 // dispositivos conectados ou retirados
    Q_INVOKABLE QVariantMap get(int row) const;      // name, path, dir, sizeText, selected
    Q_INVOKABLE QString pathFor(const QString &name) const;
    Q_INVOKABLE bool containsName(const QString &name) const;    // qualquer tipo, mesmo filtrado
    // Já existe algo com esse nome na pasta atual? Consulta a listagem completa (sem filtros,
    // com ocultos) e o próprio disco. Síncrona, pode demorar num disco lento: o PFileDialog não
    // a usa (usa checkName, que faz a mesma pergunta fora da linha da interface).
    Q_INVOKABLE bool fileExists(const QString &name) const;
    // Pergunta, fora da linha da interface, se o nome existe na pasta atual e se é uma pasta.
    // A resposta chega por nameChecked, com o mesmo número devolvido aqui. Respostas de uma
    // consulta substituída, de outra leitura (troca de pasta, recarga) ou cancelada nunca chegam.
    Q_INVOKABLE int checkName(const QString &name);
    Q_INVOKABLE void cancelCheck();
    Q_INVOKABLE bool isFolderName(const QString &name) const;
    Q_INVOKABLE int rowOfName(const QString &name) const;        // -1 se não estiver visível
    Q_INVOKABLE int rowStartingWith(const QString &prefix, int from) const;   // digitar para achar

    Q_INVOKABLE void select(int row, int mode = Replace);
    Q_INVOKABLE void selectAll(bool filesOnly = true);
    Q_INVOKABLE void clearSelection();
    Q_INVOKABLE QStringList selectedPaths(bool filesOnly) const;

    // Nomes de arquivo para "Salvar"
    Q_INVOKABLE static bool isValidName(const QString &name);
    // Acrescenta a extensão quando o nome não tem uma: a padrão, ou a do primeiro filtro "*.ext"
    Q_INVOKABLE QString completeName(const QString &name, const QString &defaultSuffix) const;
    // "Imagens (*.png *.jpg)" → { label: "Imagens", patterns: ["*.png", "*.jpg"] }
    Q_INVOKABLE static QVariantMap parseNameFilter(const QString &filter);

signals:
    void folderChanged();
    void loadingChanged();
    void readableChanged();
    void countChanged();
    void patternsChanged();
    void showHiddenChanged();
    void foldersOnlyChanged();
    void placesChanged();
    void selectionChanged();
    void readGenerationChanged();
    void checkingChanged();
    void nameChecked(int requestId, const QString &name, bool exists, bool isDir);

private:
    struct PlacesResult { QList<Perspicio::FileListing::Place> places; };
    struct ReadResult { quint64 generation = 0; QString folder; Perspicio::FileListing::Folder data; };
    struct CheckResult { int request = 0; quint64 generation = 0; QString name; bool exists = false; bool dir = false; };

    void startRead();
    void onReadFinished();
    void onPlacesFinished();
    void rebuildRows();
    bool passes(const Perspicio::FileListing::Entry &e) const;
    QString iconFor(const Perspicio::FileListing::Entry &e) const;
    void setLoading(bool v);
    void setReadable(bool v);
    void setChecking(bool v);
    void onCheckFinished();
    void invalidate();
    void emitSelectionRows();

    QString m_folder;
    QString m_readingFolder;
    QString m_loadedFolder;               // pasta a que m_all pertence (vazio durante a leitura)
    quint64 m_readGeneration = 0;         // cada leitura tem um número; só a última vale
    int m_checkRequest = 0;               // cada consulta de nome tem um número; só a última vale
    bool m_checking = false;
    bool m_loading = false;
    bool m_readable = true;
    bool m_showHidden = false;
    bool m_foldersOnly = false;
    QStringList m_patterns;
    QList<QRegularExpression> m_regexes;

    QList<Perspicio::FileListing::Entry> m_all;
    std::vector<int> m_rows;              // índices em m_all que passam pelos filtros
    std::vector<char> m_selected;         // por linha visível
    int m_selectedCount = 0;
    int m_anchor = -1;

    QVariantList m_places;

    QFutureWatcher<ReadResult> m_readWatcher;
    QFutureWatcher<PlacesResult> m_placesWatcher;
    QFutureWatcher<CheckResult> m_checkWatcher;
};
