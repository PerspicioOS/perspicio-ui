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
        connect(m_window, &QWindow::visibleChanged, this, &WindowBlur::schedule);
        connect(m_window, &QWindow::visibilityChanged, this, &WindowBlur::schedule);
    }
    emit windowChanged();
    schedule();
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
    if (!available)
        return;

    KWindowEffects::enableBlurBehind(m_window, true, Perspicio::roundedRegion(m_window->size(), m_radius));
#else
#endif
}
