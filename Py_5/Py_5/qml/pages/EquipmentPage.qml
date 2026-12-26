import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import "../components"

Page {
    id: page
    padding: 10

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        SearchBar {
            id: searchField
            Layout.fillWidth: true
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
            EmptyState { }
            
            ListView {
                id: equipmentList
                spacing: 10
                model: equipmentModel
                
                delegate: EquipmentCard {
                    width: equipmentList.width
                    equipmentName: model ? model.name : ""
                    category: model ? model.category : ""
                    status: model ? model.status : ""
                    price: model ? model.price : 0
                    equipmentId: model ? model.equipmentId : -1
                    
                    onDeleteRequested: function(id) {
                        deleteDialog.equipmentId = id
                        deleteDialog.open()
                    }
                }
            }
        }
    }


    Dialog {
        id: deleteDialog
        property int equipmentId: -1
        title: "Удаление оборудования"
        standardButtons: Dialog.Yes | Dialog.No
        
        Label {
            text: "Удалить выбранную запись?"
        }
        
        onAccepted: {
            console.log("Удаляем ID:", deleteDialog.equipmentId)
        }
    }
}
