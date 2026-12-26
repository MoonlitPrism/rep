import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

TextField {
    id: searchField
    Layout.fillWidth: true
    placeholderText: "Название или инвентарный номер"

    onTextChanged: equipmentModel.setSearchText(text)
}