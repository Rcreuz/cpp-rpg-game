import QtQuick

Window {
    width: 800
    height: 800
    visible: true
    title: qsTr("Hello World")


    Rectangle {
        id: map
        x: 0
        y: 0
        width: 800
        height: 800
        color: "#5bc252"
    }

    Rectangle {
        id: player
        x: ObjetPlayer.position.x * 20
        y: ObjetPlayer.position.y * 20
        width: 20
        height: 20
        color: "#000000"
        focus: true
        Keys.onPressed: (event)=> {
            switch (event.key){
                case Qt.Key_Z:
                    ObjetPlayer.up(); break;
                case Qt.Key_S:
                    ObjetPlayer.down(); break;
                case Qt.Key_D:
                    ObjetPlayer.right(); break;
                                case Qt.Key_Q:
                                ObjetPlayer.left(); break;
                            }
                        }
    }


}
