import QtQuick
import QtQuick.Controls

Window {
    width: 800
    height: 800
    visible: true
    title: qsTr("Jeux projet cpp")

    property bool inCombat: false
    property int currentMonsterLevel: 1

    Connections {
            target: ObjetGameMap
            function onCombat(level) {
                currentMonsterLevel = level;
                inCombat = true; //écran de combat
            }
        }

    Item {
        anchors.fill: parent
        focus: true

        property bool moveUp: false
        property bool moveDown: false
        property bool moveLeft: false
        property bool moveRight: false

        Keys.onReleased: (event) => {
            if (event.isAutoRepeat) return;

            if (event.key === Qt.Key_Up || event.key === Qt.Key_Z) moveUp = false;
            if (event.key === Qt.Key_Down || event.key === Qt.Key_S) moveDown = false;
            if (event.key === Qt.Key_Left || event.key === Qt.Key_Q) moveLeft = false;
            if (event.key === Qt.Key_Right || event.key === Qt.Key_D) moveRight = false;
        }


        Keys.onPressed: (event)=> {
            if (inCombat) return;
            if (event.key === Qt.Key_Up || event.key === Qt.Key_Z) moveUp = true; //else moveUp = false;
            if (event.key === Qt.Key_Down || event.key === Qt.Key_S) moveDown = true; //else moveDown = false;
            if (event.key === Qt.Key_Left || event.key === Qt.Key_Q) moveLeft = true; //else moveLeft = false;
            if (event.key === Qt.Key_Right || event.key === Qt.Key_D) moveRight = true; //else moveRight = false;



        }

        FrameAnimation {
                running: !inCombat // Automatically pause movement calculations during combat

                onTriggered: {
                    if(moveUp) ObjetPlayer.up();
                    if(moveDown) ObjetPlayer.down();
                    if(moveRight) ObjetPlayer.right();
                    if(moveLeft) ObjetPlayer.left();
                }
        }
        /*Keys.onPressed: (event)=> {
            if (inCombat) return;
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
        }*/

        Rectangle {
            id: map
            anchors.fill: parent
            color: "black"

            Repeater {
                model: ObjetGameMap.getVisibleTiles(ObjetPlayer.position.x, ObjetPlayer.position.y, 10)

                delegate: Rectangle {
                    width: 32
                    height: 32


                    //centrage du joueur
                    x: (modelData.x - ObjetPlayer.position.x) * 32 + (map.width / 2 - 16)
                    y: (modelData.y - ObjetPlayer.position.y) * 32 + (map.height / 2 - 16)

                     color: {
                         switch(modelData.type) {
                    //         case 0: return "#5bc252" // GRASS
                    //         case 1: return "#8b5a2b" // PATH
                    //         case 2: return "#3498db" // WATER
                             case 3: return "#228b22" // TREE
                    //         case 4: return "#2c3e50" // WALL
                             case 5: return "#006400" // BUSH
                    //         default: return "#000000"
                         }
                     }

                    Image {
                        id: image
                        width: 32
                        height: 32
                        source : switch(modelData.type) {
                            case 0: return "qrc:/assets/grass_1.png" // GRASS
                            case 1: return "qrc:/assets/sand.png" // PATH
                            case 2: return "qrc:/assets/water.png" // WATER
                            case 3: return "qrc:/assets/rock.png" // TREE
                            case 4: return "qrc:/assets/wall_1.png" // WALL
                            case 5: return "qrc:/assets/bush.png" // BUSH
                            default: return "transparent"
                        }
                        fillMode: Image.PreserveAspectFit
                    } //faut mettre l'image du joueur, là c un cercle.


                }
            }

            //joueur
            Rectangle {
                id: player
                width: 32
                height: 32
                color: "transparent"
                x: map.width / 2 - 16
                y: map.height / 2 - 16


                Image {
                    id: playerimage
                    width: 32
                    height: 32
                    source: "qrc:/assets/player.png"
                    fillMode: Image.PreserveAspectFit
                } //faut mettre l'image du joueur, là c un cercle.
            }

            Rectangle {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: 10
                width: 150; height: 100
                color: "white"
                border.color: "black"
                radius: 5
                Column {
                    anchors.centerIn: parent
                    Text { text: "HP: " + ObjetPlayer.hp + " / " + ObjetPlayer.maxHp }
                    Text { text: "Dégâts: " + ObjetPlayer.damage }
                    Text { text: "Or: " + ObjetPlayer.money + " $" }
                }
            }
            Rectangle {
                id: battleScreen
                anchors.fill: parent
                color: "#000000" // Bleu nuit
                visible: inCombat // N'apparaît que lors d'un combat !
                Text {
                    text: "Un Monstre de Niveau " + currentMonsterLevel + " apparaît !"
                    color: "white"
                    font.pixelSize: 30
                    anchors.top: parent.top
                    anchors.topMargin: 50
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                // Un carré pour représenter le monstre en attendant l'image
                Rectangle {
                    width: 150; height: 150
                    color: currentMonsterLevel === 3 ? "red" : (currentMonsterLevel === 2 ? "orange" : "yellow")
                    anchors.centerIn: parent
                    radius: 10
                }

                // Bouton pour gagner le combat
                Button {
                    text: "Attaquer et Gagner !"
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 50
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 200; height: 50
                    onClicked: {
                        ObjetPlayer.winBattle(currentMonsterLevel); // Donne les récompenses
                        inCombat = false; // Ferme l'écran de combat et rend la map
                    }
                }
            }

        }

    }
}
