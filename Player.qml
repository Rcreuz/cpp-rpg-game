import QtQuick

Item {
    Rectangle {

        id: rectangle
        x: -10
        y: -10
        width: 20
        height: 20
        color: "#00ffffff"



        Text {
            id: text1
            x: 0
            y: -19
            text: qsTr("100")
            font.pixelSize: 12
        }

        Image {
            id: image
            width: 20
            height: 20
            smooth: false
            antialiasing: false

            source: "qrc:/new/prefix1/Player.png"
            fillMode: Image.PreserveAspectFit
        }

        focus: true

    }



}
