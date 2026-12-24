// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
#include "iconprovider.h"

#include <QQmlEngine>
#include <QQmlEngineExtensionPlugin>

// Gerada pelo qt_add_qml_module: registra todos os tipos do módulo Perspicio.UI
extern void qml_register_types_Perspicio_UI();

// Plugin do módulo. Além dos tipos, registra o provedor de ícones "perspicio-icon" (0.1.3).
class PerspicioUIPlugin : public QQmlEngineExtensionPlugin
{
    Q_OBJECT
    Q_PLUGIN_METADATA(IID QQmlEngineExtensionInterface_iid)

public:
    explicit PerspicioUIPlugin(QObject *parent = nullptr)
        : QQmlEngineExtensionPlugin(parent)
    {
        volatile auto registration = &qml_register_types_Perspicio_UI;
        Q_UNUSED(registration)
    }

    void initializeEngine(QQmlEngine *engine, const char *uri) override
    {
        Q_UNUSED(uri)
        if (!engine->imageProvider(QStringLiteral("perspicio-icon")))
            engine->addImageProvider(QStringLiteral("perspicio-icon"), new PIconProvider);
    }
};

#include "plugin.moc"
