import QtQuick

Item {
    Rectangle {

        id: rectangle
        x: 0
        y: 40
        width: 40
        height: 40
        color: "#1e53b8"

        Text {
            id: text1
            x: 10
            y: -28
            text: qsTr("100")
            font.pixelSize: 12
        }

        focus: true

        Keys.onPressed: (event)=> {
                if (event.key === Qt.Key_A) {
                    console.log(event.key + " /// " + event.text);
                    event.accepted = true;
                }
            }
    }



}
