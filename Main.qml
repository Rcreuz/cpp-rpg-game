import QtQuick

Window {
    width: 800
    height: 800
    visible: true
    title: qsTr("Hello World")


    Rectangle {
        id: map
        x: -ObjetPlayer.position.x * 20
        y: -ObjetPlayer.position.y * 20
        width: 800
        height: 800
        color: "#5bc252"
        focus: true
        Keys.onPressed: (event)=> {
            switch (event.key){
                case Qt.Key_Up:
                case Qt.Key_Z:
                    ObjetPlayer.up(); break;
                case Qt.Key_Down:
                case Qt.Key_S:
                    ObjetPlayer.down(); break;
                case Qt.Key_Right:
                                case Qt.Key_D:
                                ObjetPlayer.right(); break;
                                case Qt.Key_Left:
                                case Qt.Key_Q:
                                ObjetPlayer.left(); break;
                            }
                        }

        Rectangle {
            id: rectangle23
            x: 350
            y: 302
            width: 20
            height: 20
            color: "#989898"
        }

        Rectangle {
            id: rectangle25
            x: 430
            y: 302
            width: 20
            height: 20
            color: "#989898"
        }

        Rectangle {
            id: rectangle24
            x: 250
            y: 302
            width: 100
            height: 20
            color: "#989898"
        }

        Rectangle {
            id: rectangle26
            x: 450
            y: 302
            width: 100
            height: 20
            color: "#989898"
        }

                        Rectangle {
                            id: rectangle29
                            x: 250
                            y: 82
                            width: 200
                            height: 20
                            color: "#989898"
                        }

                        Rectangle {
                            id: rectangle30
                            x: 450
                            y: 82
                            width: 100
                            height: 20
                            color: "#989898"
                        }

                        Rectangle {
                            id: rectangle27
                            x: 250
                            y: 102
                            width: 20
                            height: 200
                            color: "#989898"
                        }

                        Rectangle {
                            id: rectangle28
                            x: 530
                            y: 102
                            width: 20
                            height: 200
                            color: "#989898"
                        }

                        Rectangle {
                            id: rectangle31
                            x: 270
                            y: 102
                            width: 260
                            height: 200
                            color: "#e9e9e9"
                        }







    }

    Rectangle {
        id: fieldofvision
        x: 342
        y: 46
        width: 200
        height: 200
        color: "#00b63f4e"
        visible: false
        focus: true
        anchors.centerIn: parent

                Rectangle {
                    id: rectangle1
                    x: 0
                    y: -200
                    width: 200
                    height: 200
                    color: "#000000"
                }

                Rectangle {
                    id: rectangle2
                    x: -200
                    y: 0
                    width: 200
                    height: 200
                    color: "#000000"
                }

                Rectangle {
                    id: rectangle3
                    x: 200
                    y: 0
                    width: 200
                    height: 200
                    color: "#000000"
                }

                Rectangle {
                    id: rectangle4
                    x: 0
                    y: 200
                    width: 200
                    height: 200
                    color: "#000000"
                }

                Rectangle {
                    id: rectangle6
                    x: 20
                    y: 0
                    width: 20
                    height: 20
                    color: "#000000"
                }

                Rectangle {
                    id: rectangle10
                    x: 0
                    y: 0
                    width: 20
                    height: 20
                    color: "#000000"
                }

                Rectangle {
                    id: rectangle12
                    x: 0
                    y: 20
                    width: 20
                    height: 20
                    color: "#000000"
                }

                Rectangle {
                    id: rectangle14
                    x: 0
                    y: 180
                    width: 20
                    height: 20
                    color: "#000000"
                }

                Rectangle {
                    id: rectangle15
                    x: 0
                    y: 160
                    width: 20
                    height: 20
                    color: "#000000"
                }

                Rectangle {
                    id: rectangle16
                    x: 20
                    y: 180
                    width: 20
                    height: 20
                    color: "#000000"
                    rotation: 0
                }

                Rectangle {
                    id: rectangle7
                    x: 160
                    y: 0
                    width: 20
                    height: 20
                    color: "#000000"
                }

                Rectangle {
                    id: rectangle11
                    x: 180
                    y: 0
                    width: 20
                    height: 20
                    color: "#000000"
                }

                Rectangle {
                    id: rectangle13
                    x: 180
                    y: 20
                    width: 20
                    height: 20
                    color: "#000000"
                }

                Rectangle {
                    id: rectangle8
                    x: 160
                    y: 180
                    width: 20
                    height: 20
                    color: "#000000"
                }

                Rectangle {
                    id: rectangle17
                    x: 180
                    y: 160
                    width: 20
                    height: 20
                    color: "#000000"
                }

                Rectangle {
                    id: rectangle18
                    x: 90
                    y: 90
                    width: 20
                    height: 20
                    color: "#000000"
                }

                Rectangle {
                    id: rectangle5
                    x: -200
                    y: -200
                    width: 200
                    height: 200
                    color: "#000000"
                }

                Rectangle {
                    id: rectangle9
                    x: 200
                    y: -200
                    width: 200
                    height: 200
                    color: "#000000"
                }

                Rectangle {
                    id: rectangle19
                    x: 200
                    y: 200
                    width: 200
                    height: 200
                    color: "#000000"
                }

                Rectangle {
                    id: rectangle20
                    x: -200
                    y: 200
                    width: 200
                    height: 200
                    color: "#000000"
                }

                Rectangle {
                    id: rectangle21
                    x: 180
                    y: 180
                    width: 20
                    height: 20
                    color: "#000000"
                }
    }

    Player {
        id: player
        z: 10
        focus: true
        anchors.centerIn: parent
    }


}
