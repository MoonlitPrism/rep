import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Item {
    Layout.fillWidth: true
    Layout.fillHeight: true

    BusyIndicator { anchors.centerIn: parent; running: true }
    Label {
        anchors.top: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        text: "Загрузка..."
        topPadding: 20
    }
}