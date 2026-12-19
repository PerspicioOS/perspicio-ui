#pragma once
#include <QFileSystemWatcher>
#include <QObject>
#include <QtQml/qqmlregistration.h>

// Preferências do sistema que o Perspicio UI respeita automaticamente.
// reduceMotion: verdadeiro quando o KDE está com "Velocidade das animações" em "Instantânea"
// (AnimationDurationFactor = 0 em ~/.config/kdeglobals). Lido localmente, sem rede.
class SystemPreferences : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool reduceMotion READ reduceMotion NOTIFY reduceMotionChanged)

public:
    explicit SystemPreferences(QObject *parent = nullptr);

    bool reduceMotion() const { return m_reduceMotion; }

    // Lê o fator de animação de um arquivo no formato do kdeglobals (público para os testes)
    static double animationFactor(const QString &kdeglobalsPath);

signals:
    void reduceMotionChanged();

private:
    void reload();

    QString m_path;
    QFileSystemWatcher m_watcher;
    bool m_reduceMotion = false;
};
