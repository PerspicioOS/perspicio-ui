#pragma once
#include <QRegion>
#include <QSize>

namespace Perspicio {

// Região com cantos arredondados (para o desfoque não "vazar" nos cantos transparentes).
// Mesma conta do Fine 0.1.3 e do Iris 0.1.0.
QRegion roundedRegion(const QSize &size, int radius);

} // namespace Perspicio
