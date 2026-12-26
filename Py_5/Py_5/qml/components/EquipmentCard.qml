import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Item {
    id: root

    property string itemName: ""
    property string itemCategory: ""
    property string itemInventory: ""
    property string itemStatus: ""
    property int itemCondition: 0
    property bool itemActive: true
    property real itemPrice: 0
    property int itemId: -1

    signal editRequested(int equipmentId)
    signal deleteRequested(int equipmentId)

    implicitHeight: 110

    Rectangle {
        anchors.fill: parent
        color: root.itemActive ? "#ffffff" : "#f2f2f2"
        border.color: "#d0d0d0"
        radius: 6

        RowLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 12

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Label {
                    text: root.itemName
                    font.bold: true
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                Label {
                    text: root.itemCategory + " • " + root.itemInventory
                    opacity: 0.75
                }
            }

            ColumnLayout {
                spacing: 2
                Label { text: root.itemStatus }
                Label {
                    text: "Состояние: " + root.itemCondition + "%"
                    opacity: 0.75
                }
            }

            Label {
                text: Number(root.itemPrice).toLocaleString() + " Р"
            }

            Button {
                text: "Изменить"
                onClicked: root.editRequested(root.itemId)
            }

            Button {
                text: "Удалить"
                onClicked: root.deleteRequested(root.itemId)
            }
        }
    }
}