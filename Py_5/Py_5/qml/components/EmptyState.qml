import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

ColumnLayout {
    property string searchText: ""
    signal addRequested()
    Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter

    Label { text: "Техника не найдена"; font.bold: true; Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter }
    Label {
        text: searchText.length > 0
            ? "Измените параметры поиска"
            : "Добавьте первую единицу техники"
        Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
    }
    Button {
        visible: searchText.length === 0
        text: "Добавить технику"
        Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
        onClicked: addRequested()
    }
}