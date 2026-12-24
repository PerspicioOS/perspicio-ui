// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Perspicio.UI
import "filedialog"

// Seletor de arquivos da Perspicio UI (0.1.3), a partir do seletor da PStore 0.1.4.
// Abre arquivos (um ou vários), salva arquivos e escolhe pastas. A leitura das pastas é feita
// fora da linha da interface: pastas enormes ou dispositivos lentos não travam o app.
// Só escolhe caminhos: não abre, não grava e não executa nada.
//
//     PFileDialog {
//         id: openDialog
//         title: qsTr("Abrir imagem")
//         nameFilters: [qsTr("Imagens (*.png *.jpg *.webp)"), qsTr("Todos os arquivos (*)")]
//         onAccepted: viewer.load(selectedFile)
//     }
//     ... openDialog.open()
GlassDialog {
    id: dialog

    enum Mode { Open, Save, SelectFolder }

    // ---------- API pública ----------
    property int mode: PFileDialog.Open
    property string title
    property string acceptText                  // vazio: "Abrir", "Salvar" ou "Escolher pasta"
    property bool multiple: false               // vários arquivos (só em Open)
    property var nameFilters: []                // ["Imagens (*.png *.jpg)", "Todos os arquivos (*)"]
    property int currentFilter: 0
    property string folder                      // pasta mostrada; acompanha a navegação
    property string fileName                    // nome sugerido em Save
    property string defaultSuffix               // extensão acrescentada em Save quando falta
    property bool confirmOverwrite: true
    property bool showHidden: false             // Ctrl+H alterna

    readonly property string selectedFile: _selectedFiles.length > 0 ? _selectedFiles[0] : ""
    readonly property var selectedFiles: _selectedFiles

    signal accepted()
    signal rejected()

    // Abre na pasta indicada na primeira vez e, depois, na última pasta usada (como a PStore)
    function openAt(path) {
        if (!_everOpened || dialog.folder === "")
            dialog.folder = path
        open()
    }

    // ---------- Interno ----------
    property var _selectedFiles: []
    property bool _everOpened: false
    property bool _finishing: false
    property string _pendingPath
    readonly property var _filters: {
        const out = []
        for (let i = 0; i < nameFilters.length; ++i)
            out.push(fsModel.parseNameFilter(nameFilters[i]))
        return out
    }
    readonly property Item _ui: contentItem && contentItem.item ? contentItem.item : null
    readonly property string _acceptLabel: acceptText !== "" ? acceptText
        : mode === PFileDialog.Save ? qsTr("Salvar")
        : mode === PFileDialog.SelectFolder ? qsTr("Escolher pasta")
        : qsTr("Abrir")
    readonly property bool _canAccept: mode === PFileDialog.Save
        ? (_ui !== null && fsModel.isValidName(_ui.typedName))
        : mode === PFileDialog.SelectFolder ? fsModel.readable
        : fsModel.selectedFileCount > 0

    function _applyFilter() {
        const f = _filters ? _filters[currentFilter] : null
        fsModel.patterns = f ? f.patterns : []
    }

    function _openEntry(row) {
        const e = fsModel.get(row)
        if (!e.name) return
        if (e.dir) {
            fsModel.folder = e.path
        } else if (mode === PFileDialog.Save) {
            _ui.typedName = e.name
            _accept()
        } else if (mode === PFileDialog.Open) {
            if (!e.selected) fsModel.select(row, PFileDialogModel.Replace)
            _accept()
        }
    }

    function _accept() {
        if (mode === PFileDialog.Save) {
            let name = _ui ? _ui.typedName.trim() : ""
            if (!fsModel.isValidName(name)) return
            name = fsModel.completeName(name, defaultSuffix)
            if (fsModel.isFolderName(name)) {           // nome de uma pasta: entra nela
                fsModel.folder = fsModel.pathFor(name)
                return
            }
            const path = fsModel.pathFor(name)
            if (confirmOverwrite && fsModel.containsName(name)) {
                _pendingPath = path
                overwrite.openWith(qsTr("Substituir “%1”?").arg(name),
                                   qsTr("Já existe um arquivo com esse nome em %1. Substituir apaga o conteúdo atual.")
                                       .arg(fsModel.displayFolder),
                                   qsTr("Substituir"))
                return
            }
            _finish([path])
        } else if (mode === PFileDialog.SelectFolder) {
            const chosen = fsModel.selectedPaths(false)
            _finish(chosen.length > 0 ? [chosen[0]] : [fsModel.folder])
        } else {
            const files = fsModel.selectedPaths(true)
            if (files.length === 0) return
            _finish(multiple ? files : [files[0]])
        }
    }

    function _finish(paths) {
        _selectedFiles = paths
        _finishing = true
        close()
        accepted()
    }

    readonly property int _preferredHeight: mode === PFileDialog.Save ? 576 : 520
    width: Math.min(parent ? parent.width - 48 : 760, 760)
    height: Math.min(parent ? parent.height - 48 : _preferredHeight, _preferredHeight)

    PFileDialogModel {
        id: fsModel
        showHidden: dialog.showHidden
        foldersOnly: dialog.mode === PFileDialog.SelectFolder
        onFolderChanged: dialog.folder = folder
    }

    onCurrentFilterChanged: _applyFilter()
    onNameFiltersChanged: _applyFilter()

    onAboutToShow: {
        _everOpened = true
        _finishing = false
        _selectedFiles = []
        _applyFilter()
        fsModel.reloadPlaces()                    // dispositivos conectados ou retirados
        fsModel.folder = dialog.folder            // relê a pasta (vazio: pasta pessoal)
    }
    onOpened: {
        if (!_ui) return
        if (mode === PFileDialog.Save) {
            _ui.typedName = fileName
            _ui.focusName()
        } else {
            _ui.focusList()
        }
    }
    onClosed: if (!_finishing) rejected()

    ConfirmDialog {
        id: overwrite
        objectName: "fileDialogOverwrite"
        danger: true
        onConfirmed: dialog._finish([dialog._pendingPath])
    }

    // Conteúdo criado só na primeira abertura (como os outros diálogos da 0.1.1)
    property bool _built: false
    onVisibleChanged: if (visible) _built = true
    contentItem: Loader {
        active: dialog._built || dialog.visible
        sourceComponent: ColumnLayout {
            id: ui
            spacing: 12

            property alias typedName: nameField.text
            function focusName() {
                nameField.forceActiveFocus()
                const dot = nameField.text.lastIndexOf(".")
                nameField.select(0, dot > 0 ? dot : nameField.text.length)
            }
            function focusList() { list.forceActiveFocus() }

            Text {
                Layout.fillWidth: true
                text: dialog.title
                visible: text !== ""
                color: Theme.text
                font.pixelSize: Theme.fontTitle
                font.weight: Font.DemiBold
                elide: Text.ElideRight
                Accessible.role: Accessible.Heading
            }

            RowLayout {
                Layout.fillHeight: true
                Layout.fillWidth: true
                spacing: 12

                // Locais
                ListView {
                    id: placesList
                    Layout.preferredWidth: 180
                    Layout.fillHeight: true
                    clip: true
                    spacing: 2
                    boundsBehavior: Flickable.StopAtBounds
                    model: fsModel.places
                    activeFocusOnTab: true
                    keyNavigationEnabled: true
                    currentIndex: -1
                    Accessible.role: Accessible.List
                    Accessible.name: qsTr("Locais")
                    Keys.onPressed: event => {
                        if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
                                && placesList.currentIndex >= 0) {
                            fsModel.folder = fsModel.places[placesList.currentIndex].path
                            event.accepted = true
                        }
                    }
                    onActiveFocusChanged: if (activeFocus && currentIndex < 0 && count > 0) currentIndex = 0
                    delegate: Rectangle {
                        id: place
                        required property var modelData
                        required property int index
                        readonly property bool current: fsModel.folder === place.modelData.path
                        width: placesList.width
                        height: Theme.sidebarItemHeight
                        radius: Theme.itemRadius
                        color: current ? Theme.selected : placeHover.hovered ? Theme.hover : "transparent"
                        Accessible.role: Accessible.ListItem
                        Accessible.name: place.modelData.name
                        Accessible.selected: current
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 8
                            spacing: 10
                            FileDialogIcon {
                                name: ({ home: "home", downloads: "download", root: "computer", device: "drive" })[place.modelData.kind] ?? "folder"
                            }
                            Text {
                                Layout.fillWidth: true
                                text: place.modelData.name
                                color: Theme.text
                                font.pixelSize: Theme.fontSmall
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }
                        }
                        Rectangle {
                            anchors.fill: parent
                            radius: parent.radius
                            color: "transparent"
                            border.width: Theme.focusRingWidth
                            border.color: Theme.accent
                            visible: placesList.activeFocus && placesList.currentIndex === place.index
                        }
                        HoverHandler { id: placeHover; cursorShape: Qt.PointingHandCursor }
                        TapHandler {
                            onTapped: {
                                placesList.currentIndex = place.index
                                fsModel.folder = place.modelData.path
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        FileDialogIconButton {
                            icon: "up"
                            accessibleName: qsTr("Pasta acima")
                            available: fsModel.canGoUp
                            onClicked: fsModel.up()
                        }
                        Text {
                            Layout.fillWidth: true
                            text: fsModel.displayFolder
                            color: Theme.subtext
                            font.pixelSize: Theme.fontSmall
                            elide: Text.ElideMiddle
                            textFormat: Text.PlainText
                            Accessible.role: Accessible.StaticText
                            Accessible.name: qsTr("Pasta atual: %1").arg(text)
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: Theme.menuRadius
                        color: Theme.fieldBg

                        ListView {
                            id: list
                            objectName: "fileDialogList"
                            anchors.fill: parent
                            anchors.margins: 6
                            clip: true
                            spacing: 1
                            currentIndex: -1
                            reuseItems: true
                            boundsBehavior: Flickable.StopAtBounds
                            keyNavigationEnabled: false          // teclado tratado abaixo
                            activeFocusOnTab: true
                            model: fsModel
                            ScrollBar.vertical: ScrollBar {}
                            Accessible.role: Accessible.List
                            Accessible.name: qsTr("Arquivos de %1").arg(fsModel.displayFolder)

                            property string typed
                            Timer { id: typedReset; interval: 900; onTriggered: list.typed = "" }

                            Connections {
                                target: fsModel
                                function onModelReset() { list.currentIndex = -1; list.positionViewAtBeginning() }
                            }

                            function moveTo(row, extend) {
                                if (count === 0) return
                                row = Math.max(0, Math.min(count - 1, row))
                                currentIndex = row
                                positionViewAtIndex(row, ListView.Contain)
                                fsModel.select(row, extend && dialog.multiple ? PFileDialogModel.Extend : PFileDialogModel.Replace)
                                if (dialog.mode === PFileDialog.Save) {
                                    const e = fsModel.get(row)
                                    if (!e.dir) ui.typedName = e.name
                                }
                            }

                            Keys.onPressed: event => {
                                const shift = (event.modifiers & Qt.ShiftModifier) !== 0
                                const ctrl = (event.modifiers & Qt.ControlModifier) !== 0
                                const page = Math.max(1, Math.floor(list.height / 37) - 1)
                                switch (event.key) {
                                case Qt.Key_Down: list.moveTo(list.currentIndex + 1, shift); break
                                case Qt.Key_Up:
                                    if (event.modifiers & Qt.AltModifier) fsModel.up()
                                    else list.moveTo(list.currentIndex < 0 ? 0 : list.currentIndex - 1, shift)
                                    break
                                case Qt.Key_PageDown: list.moveTo(list.currentIndex + page, shift); break
                                case Qt.Key_PageUp: list.moveTo(list.currentIndex - page, shift); break
                                case Qt.Key_Home: list.moveTo(0, shift); break
                                case Qt.Key_End: list.moveTo(list.count - 1, shift); break
                                case Qt.Key_Return:
                                case Qt.Key_Enter:
                                    if (list.currentIndex >= 0) dialog._openEntry(list.currentIndex)
                                    else if (dialog._canAccept) dialog._accept()
                                    break
                                case Qt.Key_Backspace: fsModel.up(); break
                                case Qt.Key_Space:
                                    if (ctrl && dialog.multiple && list.currentIndex >= 0)
                                        fsModel.select(list.currentIndex, PFileDialogModel.Toggle)
                                    else if (list.currentIndex >= 0)
                                        fsModel.select(list.currentIndex, PFileDialogModel.Replace)
                                    break
                                case Qt.Key_A:
                                    if (ctrl && dialog.multiple) { fsModel.selectAll(true); break }
                                    // fall through: letra comum
                                default:
                                    if (ctrl && event.key === Qt.Key_H) {
                                        dialog.showHidden = !dialog.showHidden
                                        break
                                    }
                                    if (event.text.length === 1 && event.text.charCodeAt(0) > 32 && event.text.charCodeAt(0) !== 127 && !ctrl) {
                                        // digitar para achar: vai ao primeiro nome que começa com o texto
                                        list.typed += event.text
                                        typedReset.restart()
                                        const from = list.typed.length > 1 ? Math.max(0, list.currentIndex) : list.currentIndex + 1
                                        const row = fsModel.rowStartingWith(list.typed, from)
                                        if (row >= 0) list.moveTo(row, false)
                                        break
                                    }
                                    return
                                }
                                event.accepted = true
                            }

                            delegate: Rectangle {
                                id: entry
                                required property int index
                                required property string name
                                required property bool isDir
                                required property string sizeText
                                required property bool selected
                                required property string iconName
                                width: list.width - 8
                                height: 36
                                radius: Theme.menuItemRadius
                                color: entry.selected ? Theme.selected : entryHover.hovered ? Theme.hover : "transparent"
                                Accessible.role: Accessible.ListItem
                                Accessible.name: entry.isDir ? qsTr("Pasta %1").arg(entry.name) : entry.name
                                Accessible.selected: entry.selected
                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 10
                                    anchors.rightMargin: 12
                                    spacing: 10
                                    FileDialogIcon {
                                        name: entry.iconName
                                        color: entry.isDir ? Theme.folderBottom : Theme.text
                                    }
                                    Text {
                                        Layout.fillWidth: true
                                        text: entry.name
                                        color: Theme.text
                                        font.pixelSize: Theme.fontSmall
                                        elide: Text.ElideMiddle
                                        textFormat: Text.PlainText
                                    }
                                    Text {
                                        visible: !entry.isDir
                                        text: entry.sizeText
                                        color: Theme.subtext
                                        font.pixelSize: Theme.fontCaption
                                    }
                                }
                                Rectangle {
                                    anchors.fill: parent
                                    radius: parent.radius
                                    color: "transparent"
                                    border.width: 1
                                    border.color: Theme.accent
                                    visible: list.activeFocus && list.currentIndex === entry.index && !entry.selected
                                }
                                HoverHandler { id: entryHover }
                                TapHandler {
                                    id: entryTap
                                    acceptedModifiers: Qt.KeyboardModifierMask
                                    onTapped: {
                                        const mods = entryTap.point.modifiers
                                        list.currentIndex = entry.index
                                        list.forceActiveFocus()
                                        if (dialog.multiple && (mods & Qt.ControlModifier))
                                            fsModel.select(entry.index, PFileDialogModel.Toggle)
                                        else if (dialog.multiple && (mods & Qt.ShiftModifier))
                                            fsModel.select(entry.index, PFileDialogModel.Extend)
                                        else
                                            fsModel.select(entry.index, PFileDialogModel.Replace)
                                        if (dialog.mode === PFileDialog.Save && !entry.isDir)
                                            ui.typedName = entry.name
                                    }
                                    onDoubleTapped: dialog._openEntry(entry.index)
                                }
                            }
                        }
                        FocusRing { shown: list.activeFocus && list.currentIndex < 0; radius: Theme.menuRadius + 3 }

                        // Lendo a pasta: só aparece se demorar (evita piscar em pastas rápidas)
                        Timer { id: slowTimer; interval: 250; running: fsModel.loading }
                        Column {
                            anchors.centerIn: parent
                            spacing: 10
                            visible: fsModel.loading && !slowTimer.running
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: qsTr("Lendo a pasta…")
                                color: Theme.subtext
                                font.pixelSize: Theme.fontSmall
                            }
                            GlassProgressBar { width: 160; value: -1; running: parent.visible }
                        }

                        Text {
                            anchors.centerIn: parent
                            width: parent.width - 48
                            visible: list.count === 0 && !fsModel.loading
                            horizontalAlignment: Text.AlignHCenter
                            text: !fsModel.readable ? qsTr("Você não tem permissão para abrir esta pasta.")
                                : dialog.mode === PFileDialog.SelectFolder ? qsTr("Nenhuma pasta aqui. Você pode escolher esta mesma.")
                                : fsModel.totalCount > 0 ? qsTr("Nenhum arquivo deste tipo nesta pasta.")
                                : qsTr("Esta pasta está vazia.")
                            color: Theme.subtext
                            font.pixelSize: Theme.fontSmall
                            wrapMode: Text.Wrap
                        }
                    }
                }
            }

            // Nome do arquivo (Salvar)
            RowLayout {
                Layout.fillWidth: true
                visible: dialog.mode === PFileDialog.Save
                spacing: 12
                Text {
                    Layout.preferredWidth: 180
                    horizontalAlignment: Text.AlignRight
                    text: qsTr("Nome")
                    color: Theme.subtext
                    font.pixelSize: Theme.fontSmall
                }
                GlassTextField {
                    id: nameField
                    Layout.fillWidth: true
                    objectName: "fileDialogName"
                    placeholderText: qsTr("Nome do arquivo")
                    onAccepted: dialog._accept()
                    Keys.onDownPressed: list.forceActiveFocus()
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                // Filtros: até 4 em pílulas (como na PStore); mais do que isso, num menu
                Repeater {
                    model: dialog._filters.length <= 4 && dialog.mode !== PFileDialog.SelectFolder ? dialog._filters : []
                    FileDialogChoice {
                        required property var modelData
                        required property int index
                        text: modelData.label
                        checked: dialog.currentFilter === index
                        onClicked: dialog.currentFilter = index
                    }
                }
                PillButton {
                    id: filterMenuButton
                    visible: dialog._filters.length > 4 && dialog.mode !== PFileDialog.SelectFolder
                    text: (dialog._filters[dialog.currentFilter] ? dialog._filters[dialog.currentFilter].label : "") + "  ▾"
                    onClicked: filterMenu.popup(filterMenuButton, 0, -filterMenu.implicitHeight - 6)
                    GlassMenu { id: filterMenu }
                    Instantiator {
                        model: dialog._filters.length > 4 ? dialog._filters : []
                        delegate: GlassMenuItem {
                            required property var modelData
                            required property int index
                            text: modelData.label
                            onTriggered: dialog.currentFilter = index
                        }
                        onObjectAdded: (index, object) => filterMenu.insertItem(index, object)
                        onObjectRemoved: (index, object) => filterMenu.removeItem(object)
                    }
                }
                Text {
                    visible: dialog.multiple && fsModel.selectedFileCount > 1
                    text: qsTr("%1 arquivos selecionados").arg(fsModel.selectedFileCount)
                    color: Theme.subtext
                    font.pixelSize: Theme.fontCaption
                }
                Item { Layout.fillWidth: true }
                PillButton { text: qsTr("Cancelar"); onClicked: dialog.close() }
                PillButton {
                    objectName: "fileDialogAccept"
                    primary: true
                    text: dialog._acceptLabel
                    enabled: dialog._canAccept
                    opacity: enabled ? 1 : Theme.opacityDisabled
                    onClicked: dialog._accept()
                }
            }
        }
    }
}
