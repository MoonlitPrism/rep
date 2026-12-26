import QtQuick 2.15
import QtQuick.Controls 2.15
import "pages"

ApplicationWindow {
    id: window
    visible: true
    width: 800
    height: 600 
    title: "Equipment Manager"

    EquipmentPage {
        anchors.fill: parent
    }
}