import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

ColumnLayout {
    Label { text: backend.errorMessage; color: "red"; Layout.alignment: Qt.AlignHCenter }
    Button {
        text: "Повторить"
        Layout.alignment: Qt.AlignHCenter
    }
}