import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    BusyIndicator { anchors.centerIn: parent; running: true }
    Label { 
        anchors.top: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        text: "Загрузка..."
        topPadding: 20 
    }
}