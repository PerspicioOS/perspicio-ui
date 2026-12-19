#include "systempreferences.h"

#include <QFile>
#include <QStandardPaths>
#include <QTextStream>

SystemPreferences::SystemPreferences(QObject *parent)
    : QObject(parent)
    , m_path(QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation)
             + QStringLiteral("/kdeglobals"))
{
    // O KDE regrava o arquivo (apaga e cria de novo), então o caminho é observado outra vez
    connect(&m_watcher, &QFileSystemWatcher::fileChanged, this, &SystemPreferences::reload);
    reload();
}

double SystemPreferences::animationFactor(const QString &kdeglobalsPath)
{
    QFile file(kdeglobalsPath);
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text))
        return 1.0;

    // Leitura simples do grupo [KDE]; não usamos QSettings porque o formato do KDE tem
    // detalhes (chaves com [$e], listas) que o QSettings interpreta de outro jeito.
    QTextStream in(&file);
    bool inKde = false;
    while (!in.atEnd()) {
        const QString line = in.readLine().trimmed();
        if (line.startsWith(QLatin1Char('['))) {
            inKde = (line == QLatin1String("[KDE]"));
            continue;
        }
        if (!inKde)
            continue;
        const int eq = line.indexOf(QLatin1Char('='));
        if (eq <= 0)
            continue;
        QString key = line.left(eq).trimmed();
        const int bracket = key.indexOf(QLatin1Char('['));
        if (bracket > 0)
            key.truncate(bracket);
        if (key == QLatin1String("AnimationDurationFactor")) {
            bool ok = false;
            const double value = line.mid(eq + 1).trimmed().toDouble(&ok);
            return ok ? value : 1.0;
        }
    }
    return 1.0;
}

void SystemPreferences::reload()
{
    if (!m_watcher.files().contains(m_path) && QFile::exists(m_path))
        m_watcher.addPath(m_path);

    const bool reduce = qFuzzyIsNull(animationFactor(m_path));
    if (reduce != m_reduceMotion) {
        m_reduceMotion = reduce;
        emit reduceMotionChanged();
    }
}
