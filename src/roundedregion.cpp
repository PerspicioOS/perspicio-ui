#include "roundedregion.h"

#include <QRect>
#include <cmath>

namespace Perspicio {

QRegion roundedRegion(const QSize &size, int radius)
{
    const int w = size.width();
    const int h = size.height();
    const int r = qMin(radius, qMin(w, h) / 2);
    if (r <= 0)
        return QRegion(0, 0, w, h);

    QRegion region(0, r, w, h - 2 * r);   // miolo
    for (int y = 0; y < r; ++y) {
        // círculo de raio r centrado em (r, r): quanto a linha y "entra" a partir da borda
        const double dy = r - (y + 0.5);
        const double dx = std::sqrt(double(r) * r - dy * dy);
        const int inset = int(std::ceil(r - dx));
        const int width = w - 2 * inset;
        if (width <= 0)
            continue;
        region += QRect(inset, y, width, 1);              // linha de cima
        region += QRect(inset, h - 1 - y, width, 1);      // linha de baixo
    }
    return region;
}

} // namespace Perspicio
