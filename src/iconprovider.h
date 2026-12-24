// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
#pragma once

#include <QQuickImageProvider>

// Ícones de traço da Perspicio.UI, na cor pedida: "image://perspicio-icon/nome/RRGGBB".
// Mesmo desenho dos ícones da PStore e do PMedia (grade de 24 × 24, traço arredondado de 1,8);
// independem do tema de ícones instalado. O Qt guarda cada combinação de ícone, cor e tamanho
// uma vez só, então listas longas reaproveitam a mesma imagem.
class PIconProvider : public QQuickImageProvider
{
public:
    PIconProvider() : QQuickImageProvider(QQuickImageProvider::Image) {}
    QImage requestImage(const QString &id, QSize *size, const QSize &requestedSize) override;

    static QStringList names();          // ícones disponíveis (para testes e documentação)
};
