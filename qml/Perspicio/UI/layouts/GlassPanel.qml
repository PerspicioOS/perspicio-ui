import QtQuick
import Perspicio.UI

// Superfície flutuante (painel de informações, barra flutuante, cartões): fundo de menu,
// borda fina e cantos de 20. Para formato de pílula use radius: height / 2.
Rectangle {
    radius: Theme.dialogRadius
    color: Theme.menuBg
    border.color: Theme.border
}
