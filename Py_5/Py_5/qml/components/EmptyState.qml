import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

ColumnLayout {
    property string searchText: ""
    Layout.alignment: Qt.AlignCenter
    Label { text: "Оборудование не найдено"; font.bold: true; Layout.alignment: Qt.AlignHCenter }
    Label {
        text: searchField.text.length > 0 
            ? "Измените параметры поиска" 
            : "Добавьте первую запись"
        Layout.alignment: Qt.AlignHCenter
    }
    Button {
        visible: searchField.text.length === 0
        text: "Добавить оборудование"
        Layout.alignment: Qt.AlignHCenter
    }
}