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
        Keys.onPressed: (event)=> {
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
        }

        Rectangle {
            id: map
            anchors.fill: parent
            color: "#5bc252"

            Repeater {
                model: ObjetGameMap.getVisibleTiles(ObjetPlayer.position.x, ObjetPlayer.position.y, 35)

                delegate: Rectangle {
                    width: 32
                    height: 32


                    //centrage du joueur
                    x: (modelData.x - ObjetPlayer.position.x) * 32 + (map.width / 2 - 16)
                    y: (modelData.y - ObjetPlayer.position.y) * 32 + (map.height / 2 - 16)

                    // color: {
                    //     switch(modelData.type) {
                    //         case 0: return "#5bc252" // GRASS
                    //         case 1: return "#8b5a2b" // PATH
                    //         case 2: return "#3498db" // WATER
                    //         case 3: return "#228b22" // TREE
                    //         case 4: return "#2c3e50" // WALL
                    //         case 5: return "#006400" // BUSH
                    //         default: return "#000000"
                    //     }
                    // }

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
                            default: return "#000000"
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
                x: map.width / 2 - 16
                y: map.height / 2 - 16

                Image {
                    id: image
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
                color: "#2c3e50" // Bleu nuit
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
