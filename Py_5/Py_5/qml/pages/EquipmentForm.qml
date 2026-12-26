Page {
    id: root

    required property bool editMode
    property int equipmentId: -1

    title: editMode
        ? "Редактирование оборудования"
        : "Новое оборудование"

    function formData() {
        return {
            "name": nameField.text.trim(),
            "category": categoryBox.currentText,
            "inventory_number": inventoryField.text.trim(),
            "location": locationField.text.trim(),
            "status": statusBox.currentText,
            "responsible": responsibleField.text.trim(),
            "price": Number(priceField.text)
        }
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

    Button {
        text: root.editMode ? "Сохранить" : "Добавить"
        onClicked: {
            const data = formData()
            if (root.editMode)
                backend.updateEquipment(root.equipmentId, data)
            else
                backend.createEquipment(data)
        }
    }

    Connections {
        target: backend

        function onValidationError(field, message) {
            if (field === "name")
                nameError.text = message
            else if (field === "inventory_number")
                inventoryError.text = message
            else if (field === "price")
                priceError.text = message
        }
        function onSaved(message) {
            console.log(message)
        }
        function onErrorOccurred(message) {
            console.log("Ошибка сохранения:", message)
        }
    }
}