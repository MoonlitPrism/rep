import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Page {
    id: root

    required property bool editMode
    property int equipmentId: -1

    title: editMode ? "Редактирование техники" : "Новая техника"

    function formData() {
        return {
            "name": nameField.text.trim(),
            "category": categoryBox.currentText,
            "inventory_number": inventoryField.text.trim(),
            "year": Number(yearField.text),
            "status": statusBox.currentText,
            "location": locationField.text.trim(),
            "responsible": responsibleField.text.trim(),
            "hours": Number(hoursField.text),
            "active": activeSwitch.checked,
            "condition": Math.round(conditionSlider.value),
            "price": Number(priceField.text)
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 8

        TextField {
            id: nameField
            Layout.fillWidth: true
            placeholderText: "Название / модель"
        }
        Label { id: nameError; color: "red"; visible: text.length > 0 }

        ComboBox {
            id: categoryBox
            Layout.fillWidth: true
            model: ["Трактор", "Комбайн", "Грузовой автомобиль",
                    "Опрыскиватель", "Сеялка", "Культиватор",
                    "Погрузчик", "Прочая техника"]
        }

        TextField {
            id: inventoryField
            Layout.fillWidth: true
            placeholderText: "Инвентарный номер"
        }
        Label { id: inventoryError; color: "red"; visible: text.length > 0 }

        TextField {
            id: yearField
            Layout.fillWidth: true
            placeholderText: "Год выпуска"
            inputMethodHints: Qt.ImhDigitsOnly
            validator: IntValidator { bottom: 1950; top: 2100 }
        }
        Label { id: yearError; color: "red"; visible: text.length > 0 }

        ComboBox {
            id: statusBox
            Layout.fillWidth: true
            model: ["Исправна", "Требует обслуживания", "В ремонте", "Списана"]
        }

        TextField {
            id: locationField
            Layout.fillWidth: true
            placeholderText: "Место эксплуатации / подразделение"
        }

        TextField {
            id: responsibleField
            Layout.fillWidth: true
            placeholderText: "Ответственный"
        }

        TextField {
            id: hoursField
            Layout.fillWidth: true
            placeholderText: "Наработка / моточасы"
            inputMethodHints: Qt.ImhDigitsOnly
            validator: IntValidator { bottom: 0 }
        }
        Label { id: hoursError; color: "red"; visible: text.length > 0 }

        Switch {
            id: activeSwitch
            text: "Активна в эксплуатации"
            checked: true
        }

        Label {
            text: "Уровень технического состояния: " + Math.round(conditionSlider.value)
        }
        Slider {
            id: conditionSlider
            Layout.fillWidth: true
            from: 0
            to: 100
            stepSize: 1
            value: 80
        }

        TextField {
            id: priceField
            Layout.fillWidth: true
            placeholderText: "Стоимость"
            inputMethodHints: Qt.ImhFormattedNumbersOnly
            validator: DoubleValidator {
                bottom: 0
                decimals: 2
            }
        }
        Label { id: priceError; color: "red"; visible: text.length > 0 }

        RowLayout {
            Layout.alignment: Qt.AlignRight
            spacing: 8

            Button {
                text: "Очистить"
                onClicked: root.clearFields()
            }

            Button {
                text: "Отмена"
                onClicked: {
                    var d = root.parent
                    while (d && typeof d.close !== "function")
                        d = d.parent
                    if (d)
                        d.close()
                }
            }

            Button {
                text: root.editMode ? "Сохранить" : "Добавить"
                onClicked: {
                    nameError.text = ""
                    inventoryError.text = ""
                    yearError.text = ""
                    hoursError.text = ""
                    priceError.text = ""
                    const data = formData()
                    if (root.editMode)
                        backend.updateEquipment(root.equipmentId, data)
                    else
                        backend.createEquipment(data)
                }
            }
        }
    }

    function clearFields() {
        nameField.text = ""
        categoryBox.currentIndex = 0
        inventoryField.text = ""
        yearField.text = ""
        statusBox.currentIndex = 0
        locationField.text = ""
        responsibleField.text = ""
        hoursField.text = ""
        activeSwitch.checked = true
        conditionSlider.value = 80
        priceField.text = ""
        nameError.text = ""
        inventoryError.text = ""
        yearError.text = ""
        hoursError.text = ""
        priceError.text = ""
    }

    function loadFromModel(data) {
        nameField.text = data.name || ""
        categoryBox.currentIndex = Math.max(0, categoryBox.find(data.category || ""))
        inventoryField.text = data.inventory_number || ""
        yearField.text = data.year !== undefined ? data.year : ""
        statusBox.currentIndex = Math.max(0, statusBox.find(data.status || ""))
        locationField.text = data.location || ""
        responsibleField.text = data.responsible || ""
        hoursField.text = data.hours !== undefined ? data.hours : ""
        activeSwitch.checked = data.active !== undefined ? data.active : true
        conditionSlider.value = data.condition !== undefined ? data.condition : 0
        priceField.text = data.price !== undefined ? data.price : ""
        nameError.text = ""
        inventoryError.text = ""
        yearError.text = ""
        hoursError.text = ""
        priceError.text = ""
    }

    Connections {
        target: backend

        function onValidationError(field, message) {
            if (field === "name")
                nameError.text = message
            else if (field === "inventory_number")
                inventoryError.text = message
            else if (field === "year")
                yearError.text = message
            else if (field === "hours")
                hoursError.text = message
            else if (field === "price")
                priceError.text = message
        }

        function onSaved(message) {
            console.log(message)
            if (root.parent)
                root.parent.close()
        }

        function onErrorOccurred(message) {
            console.log("Ошибка сохранения:", message)
        }
    }
}