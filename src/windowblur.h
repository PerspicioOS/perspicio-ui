#pragma once
#include <QObject>
#include <QPointer>
#include <QTimer>
#include <QWindow>
#include <QtQml/qqmlregistration.h>

// Perspicio UI — fundo desfocado ("vidro fosco") atrás da janela, usando o efeito de desfoque
// do KWin (KDE). Funciona no Wayland e no X11 enquanto o compositor for o KWin.
// Sem o KWin, available fica falso e o Theme usa um fundo mais firme (95% em vez de 74%).
class WindowBlur : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QWindow *window READ window WRITE setWindow NOTIFY windowChanged)
    Q_PROPERTY(int radius READ radius WRITE setRadius NOTIFY radiusChanged)   // cantos (0 = quadrado)
    Q_PROPERTY(bool available READ available NOTIFY availableChanged)

public:
    explicit WindowBlur(QObject *parent = nullptr);

    QWindow *window() const { return m_window; }
    void setWindow(QWindow *window);

    int radius() const { return m_radius; }
    void setRadius(int radius);

    bool available() const { return m_available; }

signals:
    void windowChanged();
    void radiusChanged();
    void availableChanged();

private:
    void schedule();
    void scheduleForced();
    void apply();

    QPointer<QWindow> m_window;
    int m_radius = 0;
    bool m_available = false;
    // Última região enviada ao KWin (0.1.1: não reenvia a mesma região à toa)
    QSize m_appliedSize;
    int m_appliedRadius = -1;
    bool m_force = true;
    QTimer m_timer;
};
