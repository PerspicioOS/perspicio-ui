// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
#include "iconprovider.h"

#include <QBuffer>
#include <QHash>
#include <QImageReader>

using namespace Qt::StringLiterals;

namespace {
struct Glyph { const char *stroke; const char *fill = ""; };

// Desenhos copiados da PStore 0.1.4 (src/app/glyphprovider.cpp)
const QHash<QString, Glyph> &glyphs()
{
    static const QHash<QString, Glyph> table = {
        {u"home"_s, {"M4 11.2L12 4.5l8 6.7 M6 9.8V19h12V9.8 M10 19v-5h4v5"}},
        {u"download"_s, {"M12 4v11 M7.5 10.5L12 15l4.5-4.5 M5 19.5h14"}},
        {u"computer"_s, {"M4 5h16v11H4z M9.5 20h5 M12 16v4"}},
        {u"drive"_s, {"M5.5 5.5h13l1.5 8v5H4v-5z M4 13.5h16 M16.5 16.2h.4"}},
        {u"folder"_s, {"M3.5 7a1.5 1.5 0 0 1 1.5-1.5h4.5l2 2H19a1.5 1.5 0 0 1 1.5 1.5v8A1.5 1.5 0 0 1 19 18.5H5A1.5 1.5 0 0 1 3.5 17z"}},
        {u"document"_s, {"M6.5 3.5h7.5l4 4v13h-11.5z M14 3.5v4h4 M9.5 12h5.5 M9.5 15.5h5.5"}},
        {u"image"_s, {"M4 5.5h16v13H4z M4.5 16l4.5-4.5 3.5 3.5 2.5-2.5 4.5 4.5 M15.2 9.2h.4"}},
        {u"appimage"_s, {"M6.5 3.5h7.5l4 4v13h-11.5z M14 3.5v4h4 M12.2 10.5v6 M9.6 14l2.6 2.6 2.6-2.6"}},
        {u"up"_s, {"M12 19V5.5 M6 11.5l6-6 6 6"}},
        {u"check"_s, {"M5 12.5l4.5 4.5L19 7.5"}},
    };
    return table;
}
}

QStringList PIconProvider::names()
{
    QStringList n = glyphs().keys();
    n.sort();
    return n;
}

QImage PIconProvider::requestImage(const QString &id, QSize *size, const QSize &requestedSize)
{
    const Glyph g = glyphs().value(id.section(u'/', 0, 0), {"M6 6h12v12H6z"});
    QByteArray hex = id.section(u'/', 1, 1).toLatin1().left(6);
    if (hex.size() != 6 || !std::all_of(hex.cbegin(), hex.cend(), [](char c) { return std::isxdigit(uchar(c)); }))
        hex = "000000";                                     // só cores válidas entram no SVG
    const QByteArray color = '#' + hex;
    QByteArray svg = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24'>";
    if (*g.fill)
        svg += "<path d='" + QByteArray(g.fill) + "' fill='" + color + "'/>";
    if (*g.stroke)
        svg += "<path d='" + QByteArray(g.stroke) + "' fill='none' stroke='" + color
             + "' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'/>";
    svg += "</svg>";
    QBuffer buffer;
    buffer.setData(svg);
    buffer.open(QIODevice::ReadOnly);
    QImageReader reader(&buffer, "svg");
    const int side = requestedSize.width() > 0 ? std::min(requestedSize.width(), 512) : 24;
    reader.setScaledSize({side, side});
    const QImage image = reader.read();
    if (size)
        *size = image.size();
    return image;
}
