import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import "../components"
import "../pages"

Page {
    id: page
    padding: 10

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            SearchBar {
                id: searchField
                Layout.fillWidth: true
            }

            ComboBox {
                id: statusFilter
                model: ["Все", "Исправна", "Требует обслуживания", "В ремонте", "Списана"]
                onCurrentTextChanged: equipmentModel.setStatusFilter(currentText)
            }

            ComboBox {
                id: categoryFilter
                model: ["Все", "Трактор", "Комбайн", "Грузовой автомобиль",
                        "Опрыскиватель", "Сеялка", "Культиватор",
                        "Погрузчик", "Прочая техника"]
                onCurrentTextChanged: equipmentModel.setCategoryFilter(currentText)
            }

            Button {
                text: "Добавить"
                onClicked: {
                    formDialog.editMode = false
                    formDialog.equipmentId = -1
                    formDialog.open()
                }
            }
        }

        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true

            currentIndex: backend.loading ? 0
                : backend.hasError ? 1
                : equipmentModel.count === 0 ? 2
                : 3

            LoadingState { }
            ErrorState { }
            EmptyState {
                searchText: searchField.text
                onAddRequested: {
                    formDialog.editMode = false
                    formDialog.equipmentId = -1
                    formDialog.open()
                }
            }

            ListView {
                id: equipmentList
                spacing: 10
                model: equipmentModel

                delegate: EquipmentCard {
                    width: equipmentList.width
                    itemName: model.name
                    itemCategory: model.category
                    itemInventory: model.inventory_number
                    itemStatus: model.status
                    itemCondition: model.condition
                    itemActive: model.active
                    itemPrice: model.price
                    itemId: model.equipmentId

                    onDeleteRequested: function(equipmentId) {
                        deleteDialog.equipmentId = equipmentId
                        deleteDialog.open()
                    }

                    onEditRequested: function(equipmentId) {
                        formDialog.editMode = true
                        formDialog.equipmentId = equipmentId
                        formDialog.open()
                    }
                }
            }
        }
    }

    Dialog {
        id: deleteDialog
        property int equipmentId: -1
        title: "Удаление техники"
        standardButtons: Dialog.Yes | Dialog.No

        Label {
            text: "Удалить выбранную единицу техники?"
        }

        onAccepted: backend.deleteEquipment(deleteDialog.equipmentId)
    }

    Dialog {
        id: formDialog
        property bool editMode: false
        property int equipmentId: -1
        title: editMode ? "Редактирование техники" : "Новая техника"
        modal: true
        width: Math.min(page.width - 40, 480)
        height: Math.min(page.height - 40, 640)
        standardButtons: Dialog.NoButton

        contentItem: EquipmentForm {
            id: form
            editMode: formDialog.editMode
            equipmentId: formDialog.equipmentId
        }

        onOpened: {
            if (editMode) {
                for (let i = 0; i < equipmentModel.rowCount(); i++) {
                    const idx = equipmentModel.index(i, 0)
                    if (equipmentModel.data(idx, EquipmentModel.IdRole) === equipmentId) {
                        form.loadFromModel({
                            name: equipmentModel.data(idx, EquipmentModel.NameRole),
                            category: equipmentModel.data(idx, EquipmentModel.CategoryRole),
                            inventory_number: equipmentModel.data(idx, EquipmentModel.InventoryNumberRole),
                            year: equipmentModel.data(idx, EquipmentModel.YearRole),
                            status: equipmentModel.data(idx, EquipmentModel.StatusRole),
                            location: equipmentModel.data(idx, EquipmentModel.LocationRole),
                            responsible: equipmentModel.data(idx, EquipmentModel.ResponsibleRole),
                            hours: equipmentModel.data(idx, EquipmentModel.HoursRole),
                            active: equipmentModel.data(idx, EquipmentModel.ActiveRole),
                            condition: equipmentModel.data(idx, EquipmentModel.ConditionRole),
                            price: equipmentModel.data(idx, EquipmentModel.PriceRole)
                        })
                        break
                    }
                }
            } else {
                form.clearFields()
            }
        }
    }
}