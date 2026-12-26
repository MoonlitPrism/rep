import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Item {
    id: root
    required property string equipmentName
    required property string category
    required property string status
    required property real price
    required property int equipmentId
    signal editRequested()
    signal deleteRequested(int equipmentId)

    implicitHeight: 92

    RowLayout {
        anchors.fill: parent
        Label { text: root.equipmentName; Layout.fillWidth: true }
        Label { text: root.status }
        Label { text: Number(root.price).toLocaleString() + " Р" }
        Button { text: "Изменить"; onClicked: root.editRequested() }
        Button { text: "Удалить"; onClicked: root.deleteRequested(root.equipmentId) }
    }
}