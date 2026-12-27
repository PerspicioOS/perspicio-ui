#pragma once
#include <QObject>
#include <QPointer>
#include <QRegion>
#include <QTimer>
#include <QWindow>
#include <QtQml/qqmlregistration.h>

// Perspicio UI — vidro fosco atrás da janela, pelo compositor (KWin).
// Sem desfoque disponível, a GlassWindow usa fundo a 95%, em vez de 74%.
class WindowBlur : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QWindow *window READ window WRITE setWindow NOTIFY windowChanged)
    Q_PROPERTY(int radius READ radius WRITE setRadius NOTIFY radiusChanged)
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

protected:
    bool eventFilter(QObject *watched, QEvent *event) override;

private:
    void schedule();
    void scheduleForced();
    void dispatch();
    void apply(bool beforeFrame);
    void prepareSoftwareCommit(QWindow *window);
    void updateAvailability(bool available);
    void requestFrame(QWindow *window);

    QPointer<QWindow> m_window;
    int m_radius = 0;
    bool m_available = false;
    // Região vazia com efeito ligado significa a superfície inteira (cantos retos).
    QRegion m_appliedRegion;
    bool m_sentRegion = false;
    bool m_force = true;
    bool m_dirty = true;
    QTimer m_timer;
    // O protocolo Wayland é descoberto assincronamente. Só tentamos de novo durante
    // a abertura/recriação da superfície; nunca há um cronômetro periódico.
    QTimer m_retryTimer;
    int m_retriesLeft = 0;
    QMetaObject::Connection m_softwareCommit;
};
