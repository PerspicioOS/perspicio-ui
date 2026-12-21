#include "windowblur.h"

#include "roundedregion.h"

#ifdef HAVE_KWINDOWSYSTEM
#include <KWindowEffects>
#endif

WindowBlur::WindowBlur(QObject *parent)
    : QObject(parent)
{
    m_timer.setSingleShot(true);
    m_timer.setInterval(40);
    connect(&m_timer, &QTimer::timeout, this, &WindowBlur::apply);
}

void WindowBlur::setWindow(QWindow *window)
{
    if (m_window == window)
        return;

    if (m_window)
        m_window->disconnect(this);
    m_window = window;

    if (m_window) {
        connect(m_window, &QWindow::widthChanged, this, &WindowBlur::schedule);
        connect(m_window, &QWindow::heightChanged, this, &WindowBlur::schedule);
        // Ao mostrar de novo, a superfície pode ter sido recriada: reaplica sempre
        connect(m_window, &QWindow::visibleChanged, this, &WindowBlur::scheduleForced);
        connect(m_window, &QWindow::visibilityChanged, this, &WindowBlur::schedule);
    }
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

void WindowBlur::schedule()
{
    m_timer.start();
}

void WindowBlur::scheduleForced()
{
    m_force = true;
    m_timer.start();
}

void WindowBlur::apply()
{
#ifdef HAVE_KWINDOWSYSTEM
    if (!m_window || !m_window->isVisible())
        return;

    const bool available = KWindowEffects::isEffectAvailable(KWindowEffects::Effect::BlurBehind);
    if (available != m_available) {
        m_available = available;
        emit availableChanged();
    }
    if (!available) {
        m_force = true;     // quando o efeito voltar, aplica de novo
        return;
    }

    // Mesma janela, mesmo tamanho, mesmo raio: o KWin já tem essa região
    if (!m_force && m_window->size() == m_appliedSize && m_radius == m_appliedRadius)
        return;

    KWindowEffects::enableBlurBehind(m_window, true, Perspicio::roundedRegion(m_window->size(), m_radius));
    m_appliedSize = m_window->size();
    m_appliedRadius = m_radius;
    m_force = false;
#else
#endif
}
