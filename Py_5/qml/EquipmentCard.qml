import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

ListView {
    id: equipmentList
    anchors.fill: parent
    spacing: 10
    
    model: equipmentModel
    
    delegate: EquipmentModel {
        width: equipmentList.width
        equipmentName:model.name
        category: model.category
        status: model.status
        price: model.price
       }
}

Item {
    id: root
    required property string equipmentName
    required property string category
    required property string status
    required property real price
    signal editRequested()
    
    required property int equipmentId
    signal deleteRequested(int equipmentId)
    
    implicitHeight: 92
    
    RowLayout {
    anchors.fill: parent
    Label { text: root.equipmentName; Layout.fillWidth: true }
    Label { text: root.status }
    Label { text: Number(root.price).toLocaleString() + " ₽" }
    Button { text: "Изменить"; onClicked: root.editRequested() }
    }
    
    Button {
        text: "Удалить"
        onClicked: rootRequested(root.equipmentId)
    }
}

EquipmentCard {
    equipmentId: model.id
    equipmentName: model.name
    
    onDeleteRequested: function(id) {
        deleteDialog.equipmentID = id
        deleteDialog.open()
    }
}

Dialog {
    id: delete Dialog
    property int equipmentId: -1
    title: "Удаление оборудования"
    standardButtons: Dialog.Yes | Dialog.No
    
    Label {
        text: "Удалить выбранную запись?"
    }
    
    onAccepted: backend.deleteEquipment(equipmentId)
}

Page {
    id: root
    
    required property bool editMode
    property int equipmentId: -1
    
    title: editMode
        ? "Редактирование оборудования"
        : "Новое оборудование"
}

TextField {
    id: priceField
    placeholderText: "Стоимость"
    inputMethodHints: Qt.ImhFormattedNumbersOnly
    
    validator: DoubleValidator {
        bottom: 0
        decimals: 2
    }
}

function formData() {
    return {
        "name": nameField.text.trim()
        "category": categoryBox.currentText,
        "inventory_number": inventoryField.text.trim(),
        "location": locationField.text.trim(),
        "status": statusBox.currentText,
        "responsible": responsibleField.text.trim(),
        "price": Number(priceField.text)
    }
}

Button {
    text: root.editMode ? "Сохранить" "Добавить"
    
    onClicked {
        const data = formData()
                              
        if (root.editMode)
            backend.updateEquipment(root.equipmentId, data)
        else
            backend.createEquipment(data)
    }
}
