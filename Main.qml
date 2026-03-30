import QtQuick
import QtQuick.Controls

Window {
    width: 800
    height: 800
    visible: true
    title: qsTr("Jeux projet cpp")

    property bool inCombat: false
    property int currentMonsterLevel: 1

    property bool inShopAtk: false
    property bool inShopItem: false
    property bool inWinScreen: false

    Connections {
        target: ObjetGameMap
        function onOpenShop(shopType) {
        //empêche le joueur de bouger
        gameArea.moveUp = false; gameArea.moveDown = false;
        gameArea.moveLeft = false; gameArea.moveRight = false;

        if (shopType === 1) inShopAtk = true;
        if (shopType === 2) inShopItem = true;
        }
        function onCombat(level) {
            currentMonsterLevel = level;
            ObjetCombat.startCombat(level);
            inCombat = true;
        }
        function onShowMessage(msg) {
            alertText.text = msg;
            alertBox.visible = true;
            alertTimer.start();
        }
        function onWinscreen(){
            gameArea.moveUp = false; gameArea.moveDown = false;
            gameArea.moveLeft = false; gameArea.moveRight = false;
            inWinScreen = true
        }

    }
    Connections {
        target: ObjetCombat
        function onCombatEnded(playerWon) {
            if (playerWon) {
                console.log("Victoire");
                if (currentMonsterLevel >= 4) {
                    ObjetGameMap.defeatBoss(currentMonsterLevel,ObjetPlayer.x,ObjetPlayer.y);
                }
            } else {
                console.log("Défaite");
            }
            inCombat = false; //ferme l'écran de combat
            gameArea.forceActiveFocus();
        }
    }

    Item {
        id: gameArea
            anchors.fill: parent
            focus: true

            property bool moveUp: false
            property bool moveDown: false
            property bool moveLeft: false
            property bool moveRight: false

            Keys.onReleased: (event) => {
                if (event.isAutoRepeat) return;

                if (event.key === Qt.Key_Up || event.key === Qt.Key_Z) gameArea.moveUp = false;
                if (event.key === Qt.Key_Down || event.key === Qt.Key_S) gameArea.moveDown = false;
                if (event.key === Qt.Key_Left || event.key === Qt.Key_Q) gameArea.moveLeft = false;
                if (event.key === Qt.Key_Right || event.key === Qt.Key_D) gameArea.moveRight = false;
            }

            Keys.onPressed: (event)=> {
                if (inWinScreen || inCombat || inShopAtk || inShopItem || event.isAutoRepeat) return;

                if (event.key === Qt.Key_Up || event.key === Qt.Key_Z) gameArea.moveUp = true;
                if (event.key === Qt.Key_Down || event.key === Qt.Key_S) gameArea.moveDown = true;
                if (event.key === Qt.Key_Left || event.key === Qt.Key_Q) gameArea.moveLeft = true;
                if (event.key === Qt.Key_Right || event.key === Qt.Key_D) gameArea.moveRight = true;
            }

            Timer {
                id: movementTimer
                running: !inCombat && !inShopAtk && !inShopItem && (gameArea.moveUp || gameArea.moveDown || gameArea.moveLeft || gameArea.moveRight)
                repeat: true
                interval: 15//0
                onTriggered: {
                    if(gameArea.moveUp) ObjetPlayer.up();
                    if(gameArea.moveDown) ObjetPlayer.down();
                    if(gameArea.moveRight) ObjetPlayer.right();
                    if(gameArea.moveLeft) ObjetPlayer.left();
                }
            }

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
                             case 12: return "blue"
                             case 13: return "blue"
                             default: return "#000000"
                         }
                     }

                    Image {
                        id: image
                        width: 32
                        height: 32
                        source : switch(modelData.type) {
                            case 0: return "assets/grass_1.png" // GRASS_1
                            case 1: return "assets/sand.png" // PATH
                            case 2: return "assets/water.png" // WATER
                            case 3: return "assets/rock.png" // TREE
                            case 4: return "assets/wall_1.png" // WALL
                            case 5: return "assets/bush.png" // BUSH
                            case 6: return "assets/grass_2.png" // GRASS_2
                            case 7: return "assets/wall_2.png" // WALL_2
                            case 8: return "assets/wall_3.png" // WALL_3
                            case 9: return "assets/wall_top.png" // WALL_TOP
                            case 10: return "assets/floor.png" // FLOOR
                            case 11: return "assets/rock.png" // ROCK
                            case 98: return "assets/boss2.png" //BOSS1
                            case 99: return "assets/boss3.png" //BOSS2
                            case 100: return "assets/boss1.png" //BOSS3
                            default: return ""
                        }
                        fillMode: Image.PreserveAspectFit
                    }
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
                    source: "assets/player.png"
                    fillMode: Image.PreserveAspectFit
                    //smooth: false
                }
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
                color: "#CC000000"
                visible: inCombat

                Rectangle {
                    width: 320
                    height: 320
                    anchors.centerIn: parent
                    color: "#e0e0e0"
                    border.color: "black"
                    border.width: 2
                    scale: 2

                    //stats du monstre
                    Item {
                        x: 0; y: 0; width: 160; height: 160
                        Column {
                            anchors.centerIn: parent; spacing: 4
                            Text { text: ObjetCombat.monsterName + " Niv. " + currentMonsterLevel; font.bold: true; font.pixelSize: 12 }
                            Text { text: "HP: " + ObjetCombat.monsterHp + " / " + ObjetCombat.monsterMaxHp; font.pixelSize: 10; color: "red" }

                            Rectangle { width: 140; height: 1; color: "black" }

                            Text { text: "Attaque :"; font.pixelSize: 10; font.bold: true }
                            Text { text: "- Frappe " + (ObjetCombat.monsterDamage) + " dmg"; font.pixelSize: 10 }
                        }
                    }

                    //image du monstre
                    Item {
                        x: 160; y: 0; width: 160; height: 160
                        Rectangle {
                            width: 128; height: 128; anchors.centerIn: parent
                            color: "transparent"
                            Image { source: switch(currentMonsterLevel){
                                        case 1 : return "assets/buizel.png"
                                        case 2 : return "assets/monstre1.png"
                                        case 3 : return "assets/dragapult.png"
                                        case 4 : return "assets/zach.png"
                                        case 5 : return "assets/empoleon.png"
                                        case 6 : return "assets/chariz.png"
                                        default : return ""
                                    }
                                anchors.centerIn: parent; horizontalAlignment: Text.AlignHCenter ; smooth: false }
                        }
                    }

                    // image du joueur
                    Item {
                        x: 0; y: 160; width: 160; height: 160
                        Rectangle {
                            width: 128; height: 128; anchors.centerIn: parent
                            color : "transparent";
                            Image { source: "assets/ash.png"; anchors.centerIn: parent; horizontalAlignment: Text.AlignHCenter ;smooth: false}

                        }
                    }

                    //stats joueur et boutons
                    Item {
                        x: 160; y: 160; width: 160; height: 160
                        Column {
                            anchors.centerIn: parent; spacing: 6

                            Text {
                                text: "HP Joueur: " + ObjetPlayer.hp + " / " + ObjetPlayer.maxHp
                                font.bold: true; font.pixelSize: 11; color: "green"
                                anchors.horizontalCenter: parent.horizontalCenter
                            }

                            Text {
                                text: ObjetCombat.isPlayerTurn ? "C'est votre tour !" : "Le monstre attaque..."
                                color: ObjetCombat.isPlayerTurn ? "blue" : "red"
                                font.pixelSize: 10; font.italic: true
                                anchors.horizontalCenter: parent.horizontalCenter
                            }

                            Grid {
                                columns: 2; spacing: 4; anchors.horizontalCenter: parent.horizontalCenter

                                // On désactive (grise)
                                //les boutons quand c'est pas notre tour ou attaque pas dispo
                                enabled: ObjetCombat.isPlayerTurn
                                opacity: ObjetCombat.isPlayerTurn ? 1.0 : 0.5

                                Button {
                                    width: 70; height: 30; text: "Atk1"
                                    onClicked: { ObjetCombat.performAttack(1) }
                                }
                                Button {
                                    width: 70; height: 30;
                                    text: "Atk2\n[" + ObjetPlayer.atk2Uses + "]";
                                    onClicked: { ObjetCombat.performAttack(2) }
                                }
                                Button {
                                    width: 70; height: 30;
                                    text: "Atk3\n[" + ObjetPlayer.atk3Uses + "]";
                                    onClicked: { ObjetCombat.performAttack(3) }
                                }
                                Button {
                                    width: 70; height: 30;
                                    text: "Atk4\n[" + ObjetPlayer.atk4Uses + "]";
                                    onClicked: { ObjetCombat.performAttack(4) }
                                }
                            }

                            Button {
                                width: 144; height: 25; text: "Fuir"
                                anchors.horizontalCenter: parent.horizontalCenter
                                enabled: ObjetCombat.isPlayerTurn // on ne fuit pas pendant l'attaque ennemie
                                onClicked: { inCombat = false; }
                            }
                        }
                    }
                }
            }

        }

    }
    Rectangle {
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.margins: 15
        width: 150
        height: 40
        color: "#e67e22"
        border.color: "black"
        border.width: 2
        radius: 5
        z: 100

        visible: ObjetGameMap.buffTimeRemaining > 0

        Text {
            anchors.centerIn: parent
            // affiche les secondes restantes en direct
            text: "Appât : " + ObjetGameMap.buffTimeRemaining + " s"
            font.bold: true
            font.pixelSize: 16
            color: "white"
        }
    }
    // shop des attaques
    Rectangle {
        anchors.centerIn: parent; width: 400; height: 300
        color: "#2c3e50"; border.color: "white"; border.width: 3; radius: 10
        visible: inShopAtk

        Column {
            anchors.centerIn: parent; spacing: 15
            Text { text: "MAÎTRE D'ARMES"; color: "white"; font.pixelSize: 20; font.bold: true; anchors.horizontalCenter: parent.horizontalCenter }
            Text { text: "Votre Or : " + ObjetPlayer.money + " $"; color: "gold"; anchors.horizontalCenter: parent.horizontalCenter }

            Button { text: "Acheter Coup Lourd (x5) - 15$"; width: 250; onClicked: ObjetPlayer.buyAttack(2) }
            Button { text: "Acheter Soin (x3) - 25$"; width: 250; onClicked: ObjetPlayer.buyAttack(3) }
            Button { text: "Acheter Frappe Ultime (x1) - 50$"; width: 250; onClicked: ObjetPlayer.buyAttack(4) }
            Button { text: "Quitter"; width: 250; onClicked: {inShopAtk = false; gameArea.forceActiveFocus()} }
        }
    }

    // shop des objets
    Rectangle {
        anchors.centerIn: parent; width: 400; height: 300
        color: "#8e44ad"; border.color: "white"; border.width: 3; radius: 10
        visible: inShopItem

        Column {
            anchors.centerIn: parent; spacing: 15
            Text { text: "APOTHICAIRE"; color: "white"; font.pixelSize: 20; font.bold: true; anchors.horizontalCenter: parent.horizontalCenter }
            Text { text: "Votre Or : " + ObjetPlayer.money + " $"; color: "gold"; anchors.horizontalCenter: parent.horizontalCenter }

            Button { text: "Potion de Soin Max - 10$"; width: 250; onClicked: ObjetPlayer.buyHeal() }
            Button { text: "Appât à Boss (Rencontre +) - 30$"; width: 250; onClicked: ObjetPlayer.buyBuff() }
            Button { text: "Quitter"; width: 250; onClicked:{ inShopItem = false; gameArea.forceActiveFocus()} }
        }
    }
    Rectangle {
        id: alertBox
        width: 350; height: 60
        anchors.horizontalCenter: parent.horizontalCenter
        y: 100 // Un peu en dessous du haut de l'écran
        color: "#c0392b" // Rouge alerte
        radius: 10; border.color: "white"; border.width: 2
        visible: false // Caché par défaut
        z: 200

        Text {
            id: alertText
            anchors.centerIn: parent
            color: "white"; font.bold: true; font.pixelSize: 14
            horizontalAlignment: Text.AlignHCenter
        }

        Timer {
            id: alertTimer
            interval: 3000; repeat: false
            onTriggered: alertBox.visible = false
        }
    }
    Rectangle {
        id: winScreen
        visible: inWinScreen
        width: 320; height: 320
        anchors.centerIn: parent
        color: "black"
    }
}
