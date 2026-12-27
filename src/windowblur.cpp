#include "windowblur.h"

#include "roundedregion.h"

#include <QGuiApplication>
#include <QPlatformSurfaceEvent>
#include <QQuickWindow>
#include <QSGRendererInterface>

#ifdef HAVE_KWINDOWSYSTEM
#include <KWindowEffects>
#endif
#ifdef HAVE_KWAYLAND
#include <KWayland/Client/surface.h>
#endif

WindowBlur::WindowBlur(QObject *parent)
    : QObject(parent)
{
    // Agrupa largura, altura e raio alterados juntos, sem deixar a região antiga
    // parada por 40 ms a cada redimensionamento.
    m_timer.setSingleShot(true);
    m_timer.setInterval(0);
    connect(&m_timer, &QTimer::timeout, this, &WindowBlur::dispatch);
    m_retryTimer.setSingleShot(true);
    connect(&m_retryTimer, &QTimer::timeout, this, &WindowBlur::schedule);
#ifdef HAVE_KWINDOWSYSTEM
    // A primeira consulta inicializa a descoberta das interfaces do compositor.
    (void)KWindowEffects::isEffectAvailable(KWindowEffects::Effect::BlurBehind);
#endif
}

void WindowBlur::setWindow(QWindow *window)
{
    if (m_window == window)
        return;

    m_timer.stop();
    m_retryTimer.stop();
    disconnect(m_softwareCommit);
    m_softwareCommit = {};
    QPointer<QWindow> oldWindow = m_window;
    if (oldWindow) {
        oldWindow->removeEventFilter(this);
        oldWindow->disconnect(this);
    }
    m_window = window;
#ifdef HAVE_KWINDOWSYSTEM
    if (oldWindow && m_sentRegion) {
        KWindowEffects::enableBlurBehind(oldWindow, false);
        if (oldWindow->isVisible())
            requestFrame(oldWindow);
    }
#endif
    m_sentRegion = false;
    m_dirty = true;
    m_appliedRegion = {};

    if (m_window) {
        m_window->installEventFilter(this);
        // afterAnimating é emitido na thread GUI, antes da sincronização e do
        // desenho. O Wayland recebe a região correta ANTES de o buffer novo
        // ser anexado. Não depende do atraso de um timer nem de outro quadro.
        if (auto *quick = qobject_cast<QQuickWindow *>(m_window.data())) {
            connect(quick, &QQuickWindow::afterAnimating, this, [this] {
                if (m_dirty) {
                    m_timer.stop();
                    apply(true);
                }
            });
        }
        connect(m_window, &QWindow::widthChanged, this, &WindowBlur::schedule);
        connect(m_window, &QWindow::heightChanged, this, &WindowBlur::schedule);
        connect(m_window, &QWindow::visibleChanged, this, &WindowBlur::scheduleForced);
        connect(m_window, &QWindow::visibilityChanged, this, &WindowBlur::schedule);
        connect(m_window, &QWindow::windowStateChanged, this, &WindowBlur::schedule);
        connect(m_window, &QWindow::screenChanged, this, &WindowBlur::scheduleForced);
        connect(m_window, &QObject::destroyed, this, [this] {
            m_timer.stop();
            m_retryTimer.stop();
            disconnect(m_softwareCommit);
            m_softwareCommit = {};
            m_window = nullptr;
            m_sentRegion = false;
            m_dirty = true;
            m_force = true;
            m_appliedRegion = {};
            m_retriesLeft = 0;
            updateAvailability(false);
            emit windowChanged();
        });
    }
    updateAvailability(false);
    emit windowChanged();
    scheduleForced();
}

void WindowBlur::setRadius(int radius)
{
    if (m_radius == radius)
        return;
    m_radius = radius;
    emit radiusChanged();
    schedule();
}

bool WindowBlur::eventFilter(QObject *watched, QEvent *event)
{
    if (watched == m_window) {
        if (event->type() == QEvent::PlatformSurface) {
            const auto *surfaceEvent = static_cast<QPlatformSurfaceEvent *>(event);
            if (surfaceEvent->surfaceEventType() == QPlatformSurfaceEvent::SurfaceCreated) {
                scheduleForced();
            } else {
                // A mesma QWindow pode ganhar outra wl_surface ao voltar à tela.
                m_timer.stop();
                m_retryTimer.stop();
                disconnect(m_softwareCommit);
                m_softwareCommit = {};
                m_force = true;
                m_dirty = true;
            }
        } else if (event->type() == QEvent::Expose && m_window->isExposed()) {
            if (m_dirty || m_force || !m_available)
                schedule();
        } else if (event->type() == QEvent::WindowStateChange) {
            schedule();
        } else if (event->type() == QEvent::DevicePixelRatioChange) {
            scheduleForced();
        }
    }
    return QObject::eventFilter(watched, event);
}

void WindowBlur::schedule()
{
    m_dirty = true;
    // Não reinicia a espera: redimensionamentos contínuos não adiam a atualização.
    if (!m_timer.isActive())
        m_timer.start();
}

void WindowBlur::scheduleForced()
{
    m_force = true;
    m_dirty = true;
    m_retryTimer.stop();
    m_retriesLeft = 2;
    if (m_window && m_window->isVisible())
        schedule();
    else
        m_timer.stop();
}

void WindowBlur::updateAvailability(bool available)
{
    if (available != m_available) {
        m_available = available;
        emit availableChanged();
    }
}

void WindowBlur::dispatch()
{
    if (!m_dirty || !m_window || !m_window->isVisible() || !m_window->handle())
        return;
    if (auto *quick = qobject_cast<QQuickWindow *>(m_window.data())) {
        // Uma alteração só da região também precisa de um quadro. Não envia
        // a região aqui: afterAnimating captura o estado final deste quadro.
        if (quick->isExposed() && quick->visibility() != QWindow::Minimized) {
            quick->update();
            quick->requestUpdate();
        }
    } else {
        apply(false);
    }
}

void WindowBlur::prepareSoftwareCommit(QWindow *window)
{
#ifdef HAVE_KWAYLAND
    auto *quick = qobject_cast<QQuickWindow *>(window);
    // O renderizador software roda na thread GUI. O flush do backing store
    // pode não entregar um buffer se os pixels forem idênticos. Completa a
    // transação do protocolo depois do frameSwapped, nunca antes do desenho.
    // Não toca em superfícies do renderizador RHI/threaded.
    if (quick && QGuiApplication::platformName().startsWith(QStringLiteral("wayland"))
        && quick->rendererInterface()->graphicsApi() == QSGRendererInterface::Software) {
        if (quick == m_window)
            disconnect(m_softwareCommit);
        const auto pending = connect(quick, &QQuickWindow::frameSwapped, quick,
            [quick] {
                if (!quick->isVisible() || !quick->isExposed() || !quick->handle())
                    return;
                if (auto *surface = KWayland::Client::Surface::fromWindow(quick))
                    surface->commit(KWayland::Client::Surface::CommitFlag::None);
            }, Qt::SingleShotConnection);
        if (quick == m_window)
            m_softwareCommit = pending;
    }
#else
    Q_UNUSED(window);
#endif
}

void WindowBlur::requestFrame(QWindow *window)
{
    prepareSoftwareCommit(window);
    if (auto *quick = qobject_cast<QQuickWindow *>(window))
        quick->update();
    window->requestUpdate();
}

void WindowBlur::apply(bool beforeFrame)
{
#ifdef HAVE_KWINDOWSYSTEM
    if (!m_window || !m_window->isVisible() || !m_window->handle()
        || m_window->visibility() == QWindow::Minimized || m_window->size().isEmpty())
        return;

    m_dirty = false;
    if (!KWindowEffects::isEffectAvailable(KWindowEffects::Effect::BlurBehind)) {
        m_force = true;
        // A interface pode ainda estar chegando na primeira abertura no Wayland.
        // Reconsulta duas vezes, com limite, mesmo se a pessoa não mexer a janela.
        if (!m_retryTimer.isActive() && m_retriesLeft > 0) {
            const int delay = m_retriesLeft == 2 ? 60 : 180;
            --m_retriesLeft;
            m_retryTimer.start(delay);
        }
        updateAvailability(false);
        return;
    }
    m_retryTimer.stop();
    m_retriesLeft = 0;

    // O contrato de KWindowEffects define região nula como desfoque da janela
    // inteira. Não fica presa às dimensões anteriores durante maximização,
    // tela cheia ou alterações de escala com a janela maximizada.
    // O estado nativo é autoritativo: o binding QML do raio pode ainda não
    // ter sido processado. Janela maximizada ou fullscreen nunca recebe a
    // região arredondada das dimensões anteriores.
    const bool square = m_radius <= 0
        || m_window->windowStates().testFlag(Qt::WindowMaximized)
        || m_window->windowStates().testFlag(Qt::WindowFullScreen);
    const QRegion region = square ? QRegion() : Perspicio::roundedRegion(m_window->size(), m_radius);
    if (m_force || !m_sentRegion || region != m_appliedRegion) {
        KWindowEffects::enableBlurBehind(m_window, true, region);
        m_appliedRegion = region;
        m_sentRegion = true;
        m_force = false;
        if (beforeFrame)
            prepareSoftwareCommit(m_window);
        else
            requestFrame(m_window);
    }
    updateAvailability(true);
#else
    Q_UNUSED(beforeFrame);
    m_dirty = false;
#endif
}
