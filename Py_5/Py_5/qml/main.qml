import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

ApplicationWindow {
    id: window
    width: 400
    height: 300
    visible: true
    title: "Python <-> QML Bridge"

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 15
        width: parent.width * 0.8

        TextField {
            id: inputField
            placeholderText: "Type something here..."
            Layout.fillWidth: true
        }

        Button {
            text: "Send to Python"
            Layout.fillWidth: true
            onClicked: {
                var response = bridge.processText(inputField.text);
                
                resultLabel.text = response;
            }
        }

        Text {
            id: resultLabel
            text: "Waiting for input..."
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
        }
    }
}