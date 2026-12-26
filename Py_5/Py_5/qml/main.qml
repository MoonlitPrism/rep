import QtQuick 2.15
import QtQuick.Controls 2.15
import "pages"

ApplicationWindow {
    id: window
    visible: true
    width: 900
    height: 650
    title: "Учёт сельскохозяйственной техники"

    EquipmentPage {
        anchors.fill: parent
    }
}