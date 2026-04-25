import QtQuick
import QtQuick.Controls.Basic
import QtMultimedia

Window {
    width: 800
    height: 800
    visible: true
    title: qsTr("Le Fléau du Seigneur Sombre (projet cpp")


    // Musique d'ambiance
    MediaPlayer {
        id: musicExploration
        source: "assets/exploration.mp3"
        loops: MediaPlayer.Infinite
        audioOutput: AudioOutput { volume: globalVolume }
        autoPlay: true
    }

    // musique de victoire
    MediaPlayer {
        id: musicWin
        source: "assets/victory.mp3"
        loops: 1
        audioOutput: AudioOutput { volume: globalVolume }
    }

    property double globalVolume: 0.5

    property bool inCombat: false
    property int currentMonsterLevel: 1

    property bool inShopAtk: false
    property bool inShopItem: false
    property bool inWinScreen: false

    property bool isAttacking: false

    Timer {
        id: attackTimer
        interval: 1000
        repeat: false
        onTriggered: isAttacking = false
    }


    property bool inTuto: true // On commence le jeu en mode tuto

    readonly property string infoArmurier: "• Coup Lourd : Dégâts +25 (5% de chance de rater).\n• Frappe Magique : Dégâts +50 (10% de chance de rater).\n• Frappe Ultime : Dégâts +100 (15% de chance de rater)."

    readonly property string infoApothicaire: "• Potion : Rend 50 PV instantanément.\n• Appât : Augmente la probabilité de croiser des monstres de niveau 3 pendant 1 minute.\n• Effet Troublant : Augmente vos chances d'esquiver une attaque à 30% pendant 1 minute."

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
                if (currentMonsterLevel === 6) {
                    inWinScreen = true;
                    musicExploration.stop();
                    musicWin.play();
                }
            } else {
                console.log("Défaite");
            }
            inCombat = false; //ferme l'écran de combat
            gameArea.forceActiveFocus();
        }
        function onAttackMiss(attackIndex) {
            if (attackIndex > 0) {
                // Le joueur rate
                combatAlertText.text = "Vous avez raté votre attaque !";
                combatAlertText.color = "#3498db";
            } else {
                // Le monstre rate
                combatAlertText.text = ObjetCombat.monsterName + " a raté son attaque !";
                combatAlertText.color = "#e74c3c";
            }

            combatAlertBox.visible = true;
            combatAlertTimer.start();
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
                if (inTuto || inWinScreen || inCombat || inShopAtk || inShopItem || event.isAutoRepeat) return;

                if (event.key === Qt.Key_Up || event.key === Qt.Key_Z) gameArea.moveUp = true;
                if (event.key === Qt.Key_Down || event.key === Qt.Key_S) gameArea.moveDown = true;
                if (event.key === Qt.Key_Left || event.key === Qt.Key_Q) gameArea.moveLeft = true;
                if (event.key === Qt.Key_Right || event.key === Qt.Key_D) gameArea.moveRight = true;
            }

            Timer {
                id: movementTimer
                running: !inCombat && !inShopAtk && !inShopItem && (gameArea.moveUp || gameArea.moveDown || gameArea.moveLeft || gameArea.moveRight)
                repeat: true
                interval: 150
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
                            case 3: return "assets/grass_2.png" // TREE
                            case 4: return "assets/wall_1.png" // WALL
                            case 5: return "assets/bush.png" // BUSH
                            case 6: return "assets/grass_2.png" // GRASS_2
                            case 7: return "assets/wall_2.png" // WALL_2
                            case 8: return "assets/wall_3.png" // WALL_3
                            case 9: return "assets/wall_top.png" // WALL_TOP
                            case 10: return "assets/floor.png" // FLOOR
                            case 11: return "assets/rock.png" // ROCK
                            case 98: return "assets/bossvert.png" //BOSS1
                            case 99: return "assets/bossbleu.png" //BOSS2
                            case 100: return "assets/bossrouge.png" //BOSS3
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

            Item {
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                visible: !inCombat
                width: 21 * 32
                z: 100

                Rectangle {
                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.margins: 15
                    width: 120; height: 40
                    color: "#CC1c2227"
                    radius: 8; border.color: "#f1c40f"; border.width: 2

                    Text {
                        anchors.centerIn: parent
                        text:  ObjetPlayer.money + " $"
                        color: "#f1c40f"; font.bold: true; font.pixelSize: 18
                    }
                }

                // barre d'état du joueur
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 70
                    color: "#EE1c2227"
                    border.color: "#3e4a54"; border.width: 3

                    Row {
                        anchors.fill: parent
                        anchors.leftMargin: 15
                        anchors.rightMargin: 15
                        spacing: 30

                        // hp
                        Item {
                            width: 240; height: parent.height
                            Text {
                                text: "HP"
                                color: "white"; font.bold: true; font.pixelSize: 16
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                x: 30
                                width: 190; height: 25
                                color: "#4a0b0b"; radius: 12; border.color: "black"; border.width: 2

                                Rectangle {
                                    width: Math.max(0, (ObjetPlayer.hp / ObjetPlayer.maxHp) * parent.width)
                                    height: parent.height
                                    color: "#e74c3c"; radius: 12
                                    Behavior on width { NumberAnimation { duration: 300 } }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: ObjetPlayer.hp + " / " + ObjetPlayer.maxHp
                                    color: "white"; font.bold: true; font.pixelSize: 14
                                }
                            }
                        }

                        Item {
                            width: 60; height: parent.height
                            Column {
                                anchors.centerIn: parent
                                Text { text: "Force"; color: "gray"; font.bold: true; font.pixelSize: 12; anchors.horizontalCenter: parent.horizontalCenter }
                                Text { text: ObjetPlayer.damage; color: "white"; font.bold: true; font.pixelSize: 20; anchors.horizontalCenter: parent.horizontalCenter }
                            }
                        }

                        Item {
                            width: 240; height: parent.height
                            Row {
                                anchors.centerIn: parent
                                spacing: 25
                                Column {
                                    Text { text: "Lourd"; color: "#3498db"; font.bold: true; font.pixelSize: 12; anchors.horizontalCenter: parent.horizontalCenter }
                                    Text { text: "x " + ObjetPlayer.atk2Uses; color: "white"; font.bold: true; font.pixelSize: 18; anchors.horizontalCenter: parent.horizontalCenter }
                                }
                                Column {
                                    Text { text: "Magique"; color: "#2ecc71"; font.bold: true; font.pixelSize: 12; anchors.horizontalCenter: parent.horizontalCenter }
                                    Text { text: "x " + ObjetPlayer.atk3Uses; color: "white"; font.bold: true; font.pixelSize: 18; anchors.horizontalCenter: parent.horizontalCenter }
                                }
                                Column {
                                    Text { text: "Ultime"; color: "#9b59b6"; font.bold: true; font.pixelSize: 12; anchors.horizontalCenter: parent.horizontalCenter }
                                    Text { text: "x " + ObjetPlayer.atk4Uses; color: "white"; font.bold: true; font.pixelSize: 18; anchors.horizontalCenter: parent.horizontalCenter }
                                }
                            }
                        }
                    }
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

                    Image { source: "assets/battlebackground.png" }

                    //stats du monstre
                    Item {
                        x: 0; y: 0; width: 160; height: 160

                        Column {
                            anchors.centerIn: parent; spacing: 12

                            Rectangle {
                                width: 140; height: 24
                                color: "#2c3e50"
                                border.color: "#1a252f"
                                border.width: 2
                                radius: 4

                                Text {
                                    text: ObjetCombat.monsterName + " - Nv. " + currentMonsterLevel
                                        color: "white"
                                        font.bold: true; font.pixelSize: 11
                                        anchors.centerIn: parent
                                }
                            }

                            Rectangle {
                                width: 140; height: 18
                                color: "#4a0b0b"
                                radius: 4; border.color: "black"; border.width: 1

                                Rectangle {
                                    width: Math.max(0, (ObjetCombat.monsterHp / ObjetCombat.monsterMaxHp) * parent.width)
                                    height: parent.height
                                    color: "#e74c3c"
                                    radius: 4
                                    Behavior on width { NumberAnimation { duration: 300 } }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: ObjetCombat.monsterHp + " / " + ObjetCombat.monsterMaxHp
                                    color: "white"; font.bold: true; font.pixelSize: 10
                                }
                            }

                            Rectangle {
                                width: 140; height: 42
                                color: "#1c2227"
                                border.color: "#e74c3c"
                                border.width: 2
                                radius: 6

                                Column {
                                    anchors.centerIn: parent; spacing: 2

                                    Text {
                                        text: "Prochaine attaque :"
                                        font.pixelSize: 9; font.italic: true; color: "#bdc3c7"
                                        anchors.horizontalCenter: parent.horizontalCenter
                                    }

                                    Row {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        spacing: 5
                                        Text { text: "⚔"; font.pixelSize: 12; anchors.verticalCenter: parent.verticalCenter }
                                        Text {
                                            text: ObjetCombat.monsterDamage + " Dégâts"
                                            font.pixelSize: 12; font.bold: true; color: "#ff6b6b"
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                    }
                                }
                            }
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
                            Image {
                                source: isAttacking ? "assets/ash1.png" : "assets/ash.png"
                                anchors.centerIn: parent
                                width: 128
                                height: 128
                                fillMode: Image.PreserveAspectFit
                                smooth: false
                            }

                        }
                    }

                    //stats joueur et boutons
                    Item {
                        x: 160; y: 160; width: 160; height: 160

                        Column {
                            anchors.centerIn: parent; spacing: 6

                            Rectangle {
                                width: 144; height: 16
                                anchors.horizontalCenter: parent.horizontalCenter
                                color: "#0b4a1c"; radius: 4; border.color: "black"; border.width: 1
                                Rectangle {
                                    width: Math.max(0, (ObjetPlayer.hp / ObjetPlayer.maxHp) * parent.width)
                                    height: parent.height; color: "#27ae60"; radius: 4
                                    Behavior on width { NumberAnimation { duration: 300 } }
                                    }
                                    Text {
                                        anchors.centerIn: parent
                                        text: ObjetPlayer.hp + " / " + ObjetPlayer.maxHp
                                        color: "white"; font.bold: true; font.pixelSize: 10
                                    }
                                }

                                Text {
                                    text: ObjetCombat.isPlayerTurn ? "C'est votre tour !" : "Le monstre attaque..."
                                    color: ObjetCombat.isPlayerTurn ? "#2980b9" : "#c0392b"
                                    font.pixelSize: 9; font.italic: true; font.bold: true
                                    anchors.horizontalCenter: parent.horizontalCenter
                                }

                                // Grille des 4 attaques
                                Grid {
                                    columns: 2; spacing: 4; anchors.horizontalCenter: parent.horizontalCenter
                                    enabled: ObjetCombat.isPlayerTurn
                                    opacity: ObjetCombat.isPlayerTurn ? 1.0 : 0.5

                                    Button {
                                        width: 72; height: 30
                                        onClicked: { isAttacking = true
                                            attackTimer.restart()
                                            ObjetCombat.performAttack(1) }
                                        contentItem: Item {
                                        anchors.fill: parent
                                        Text { text: "Normal"; color: "white"; font.bold: true; font.pixelSize: 10; anchors.centerIn: parent }
                                        }
                                        background: Rectangle { color: parent.down ? "#1e3d40" : (parent.hovered ? "#3c6e73" : "#2a525a"); radius: 4; border.color: "#162b2e"; border.width: 1 }
                                    }

                                    Button {
                                        width: 72; height: 30
                                        enabled: ObjetPlayer.atk2Uses > 0; opacity: enabled ? 1.0 : 0.4
                                        onClicked: {
                                            isAttacking = true
                                            attackTimer.restart()
                                            ObjetCombat.performAttack(2) }
                                        contentItem: Item {
                                        anchors.fill: parent
                                        Text { text: "Lourd"; color: "white"; font.bold: true; font.pixelSize: 10; anchors.centerIn: parent; anchors.verticalCenterOffset: -2 }
                                        Text { text: "x" + ObjetPlayer.atk2Uses; color: "white"; font.bold: true; font.pixelSize: 8; anchors.bottom: parent.bottom; anchors.right: parent.right; anchors.bottomMargin: 2; anchors.rightMargin: 4 }
                                        }
                                        background: Rectangle { color: parent.down ? "#1e3d40" : (parent.hovered ? "#3c6e73" : "#2a525a"); radius: 4; border.color: "#162b2e"; border.width: 1 }
                                    }

                                    Button {
                                        width: 72; height: 30
                                        enabled: ObjetPlayer.atk3Uses > 0; opacity: enabled ? 1.0 : 0.4
                                        onClicked: {

                                            isAttacking = true
                                            attackTimer.restart()
                                            ObjetCombat.performAttack(3) }
                                        contentItem: Item {
                                        anchors.fill: parent
                                        Text { text: "Magique"; color: "white"; font.bold: true; font.pixelSize: 10; anchors.centerIn: parent; anchors.verticalCenterOffset: -2 }
                                        Text { text: "x" + ObjetPlayer.atk3Uses; color: "white"; font.bold: true; font.pixelSize: 8; anchors.bottom: parent.bottom; anchors.right: parent.right; anchors.bottomMargin: 2; anchors.rightMargin: 4 }
                                        }
                                        background: Rectangle { color: parent.down ? "#1e3d40" : (parent.hovered ? "#3c6e73" : "#2a525a"); radius: 4; border.color: "#162b2e"; border.width: 1 }
                                    }

                                    Button {
                                        width: 72; height: 30
                                        enabled: ObjetPlayer.atk4Uses > 0; opacity: enabled ? 1.0 : 0.4
                                        onClicked: {
                                            isAttacking = true
                                            attackTimer.restart()

                                            ObjetCombat.performAttack(4) }
                                        contentItem: Item {
                                        anchors.fill: parent
                                        Text { text: "Ultime"; color: "white"; font.bold: true; font.pixelSize: 10; anchors.centerIn: parent; anchors.verticalCenterOffset: -2 }
                                        Text { text: "x" + ObjetPlayer.atk4Uses; color: "white"; font.bold: true; font.pixelSize: 8; anchors.bottom: parent.bottom; anchors.right: parent.right; anchors.bottomMargin: 2; anchors.rightMargin: 4 }
                                        }
                                        background: Rectangle { color: parent.down ? "#5b1e4a" : (parent.hovered ? "#8e3575" : "#6e255a"); radius: 4; border.color: "#3d1231"; border.width: 1 }
                                    }
                                }

                                Button {
                                    width: 148; height: 26
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    enabled: ObjetCombat.isPlayerTurn
                                    onClicked: { inCombat = false; gameArea.forceActiveFocus(); }
                                    contentItem: Text {
                                    text: "Prendre la Fuite"; color: "white"; font.bold: true; font.pixelSize: 10;
                                    horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                                    }
                                    background: Rectangle {
                                    color: parent.down ? "#601414" : (parent.hovered ? "#a32626" : "#8c1c1c")
                                    radius: 4; border.color: "#4a0b0b"; border.width: 1
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Row {
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.margins: 15
        spacing: 10
        z: 110

        Rectangle {
            width: 150; height: 40
            color: "#e67e22"; border.color: "white"; border.width: 2; radius: 5
            visible: ObjetGameMap.buffTimeRemaining > 0

            Text {
                anchors.centerIn: parent
                text: "🥩 Appât : " + ObjetGameMap.buffTimeRemaining + "s"
                font.bold: true; font.pixelSize: 14; color: "white"
                }
            }

            Rectangle {
                width: 150; height: 40
                color: "#8e44ad"; border.color: "white"; border.width: 2; radius: 5
                visible: ObjetGameMap.evasionTimeRemaining > 0

                Text {
                    anchors.centerIn: parent
                    text: "🌀 Troublé : " + ObjetGameMap.evasionTimeRemaining + "s"
                    font.bold: true; font.pixelSize: 14; color: "white"
                }
            }
        }
        Rectangle {
            id: infoPopup
            anchors.fill: parent
            color: "#CC000000"
            visible: false
            z: 600

            property string currentText: ""

            Rectangle {
                width: 400; height: 300
                color: "#2c3e50"
                border.color: "#3498db"
                border.width: 3
                radius: 15
                anchors.centerIn: parent

                Column {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 20

                    Text {
                        text: "DESCRIPTION DES ITEMS"
                        color: "#f1c40f"
                        font.bold: true; font.pixelSize: 18
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    Text {
                        text: infoPopup.currentText
                        color: "white"
                        font.pixelSize: 15
                        width: parent.width
                        wrapMode: Text.WordWrap
                        lineHeight: 1.2
                    }

                    Button {
                        text: "FERMER"
                        anchors.horizontalCenter: parent.horizontalCenter
                        onClicked: infoPopup.visible = false
                    }
                }
            }
        }
        Rectangle {
            anchors.fill: parent
            color: "#CC000000"
            visible: inShopAtk || inShopItem
            z: 150 // S'affiche au-dessus de la map
        }

        Item {
            anchors.centerIn: parent
            width: 380; height: 380
            visible: inShopAtk
            z: 151

            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 20
                color: "#1c2227"
                radius: 8
                border.color: "#3e4a54"
                border.width: 4
                Button {
                    text: "i"
                    width: 30; height: 30
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 10

                    contentItem: Text { text: "i"; color: "white"; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    background: Rectangle { color: "#3498db"; radius: 15; border.color: "white" }

                    onClicked: {
                        infoPopup.currentText = infoArmurier;
                        infoPopup.visible = true;
                    }
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 12
                    width: parent.width * 0.85

                    Text {
                        text: "Or disponible: " + ObjetPlayer.money + " $"
                        color: "#f1c40f"
                        font.bold: true; font.pixelSize: 16
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    Button {
                        width: parent.width; height: 50
                        onClicked: ObjetPlayer.buyAttack(2)
                        contentItem: Text { text: "Coup Lourd (x5) - 25$"; color: "white"; font.bold: true; font.pixelSize: 14; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        background: Rectangle { color: parent.down ? "#1e3d40" : (parent.hovered ? "#3c6e73" : "#2a525a"); radius: 4; border.color: "#162b2e"; border.width: 2 }
                    }
                    Button {
                        width: parent.width; height: 50
                        onClicked: ObjetPlayer.buyAttack(3)
                        contentItem: Text { text: "Attaque Magique (x3) - 50$"; color: "white"; font.bold: true; font.pixelSize: 14; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        background: Rectangle { color: parent.down ? "#1e3d40" : (parent.hovered ? "#3c6e73" : "#2a525a"); radius: 4; border.color: "#162b2e"; border.width: 2 }
                    }
                    Button {
                        width: parent.width; height: 50
                        onClicked: ObjetPlayer.buyAttack(4)
                        contentItem: Text { text: "Frappe Ultime (x1) - 300$"; color: "white"; font.bold: true; font.pixelSize: 14; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        background: Rectangle { color: parent.down ? "#1e3d40" : (parent.hovered ? "#3c6e73" : "#2a525a"); radius: 4; border.color: "#162b2e"; border.width: 2 }
                    }
                }

                Button {
                    width: 120; height: 40
                    anchors.bottom: parent.bottom; anchors.bottomMargin: 15
                    anchors.right: parent.right; anchors.rightMargin: 15
                    onClicked: { inShopAtk = false; gameArea.forceActiveFocus() }
                    contentItem: Text { text: "Quitter"; color: "white"; font.bold: true; font.pixelSize: 14; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    background: Rectangle { color: parent.down ? "#601414" : (parent.hovered ? "#a32626" : "#8c1c1c"); radius: 4; border.color: "#4a0b0b"; border.width: 2 }
                }
            }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 0
                width: 260; height: 40
                color: "#d4c4a8"
                radius: 5; border.color: "#8a7350"; border.width: 2
                Text { text: "MAÎTRE D'ARMES"; anchors.centerIn: parent; color: "#3e2a14"; font.bold: true; font.pixelSize: 18 }
            }
        }
        Item {
            anchors.centerIn: parent
            width: 380; height: 380
            visible: inShopItem
            z: 151

            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 20
                color: "#1c2227"
                radius: 8; border.color: "#3e4a54"; border.width: 4

                Button {
                    text: "i"
                    width: 30; height: 30
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 10

                    contentItem: Text { text: "i"; color: "white"; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    background: Rectangle { color: "#9b59b6"; radius: 15; border.color: "white" }

                    onClicked: {
                        infoPopup.currentText = infoApothicaire;
                        infoPopup.visible = true;
                    }
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 12
                    width: parent.width * 0.85

                    Text {
                        text: "Or disponible: " + ObjetPlayer.money + " $"
                        color: "#f1c40f"; font.bold: true; font.pixelSize: 16
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    Button {
                        width: parent.width; height: 50
                        onClicked: ObjetPlayer.buyHeal()
                        contentItem: Text { text: "Potion de Soin - 5$"; color: "white"; font.bold: true; font.pixelSize: 14; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        background: Rectangle { color: parent.down ? "#1e3d40" : (parent.hovered ? "#3c6e73" : "#2a525a"); radius: 4; border.color: "#162b2e"; border.width: 2 }
                    }
                    Button {
                        width: parent.width; height: 50
                        onClicked: ObjetPlayer.buyBuff()
                        contentItem: Text { text: "Appât - 100$"; color: "white"; font.bold: true; font.pixelSize: 14; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        background: Rectangle { color: parent.down ? "#1e3d40" : (parent.hovered ? "#3c6e73" : "#2a525a"); radius: 4; border.color: "#162b2e"; border.width: 2 }
                    }
                    Button {
                        width: parent.width; height: 50
                        onClicked: ObjetPlayer.buyEvasionBuff()
                        contentItem: Text { text: "Effet Troublant - 500$"; color: "white"; font.bold: true; font.pixelSize: 13; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        background: Rectangle { color: parent.down ? "#1e3d40" : (parent.hovered ? "#3c6e73" : "#2a525a"); radius: 4; border.color: "#162b2e"; border.width: 2 }
                    }
                }

                Button {
                    width: 120; height: 40
                    anchors.bottom: parent.bottom; anchors.bottomMargin: 15
                    anchors.right: parent.right; anchors.rightMargin: 15
                    onClicked: { inShopItem = false; gameArea.forceActiveFocus() }
                    contentItem: Text { text: "Quitter"; color: "white"; font.bold: true; font.pixelSize: 14; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    background: Rectangle { color: parent.down ? "#601414" : (parent.hovered ? "#a32626" : "#8c1c1c"); radius: 4; border.color: "#4a0b0b"; border.width: 2 }
                }
            }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 0
                width: 260; height: 40
                color: "#d4c4a8"
                radius: 5; border.color: "#8a7350"; border.width: 2
                Text { text: "APOTHICAIRE"; anchors.centerIn: parent; color: "#3e2a14"; font.bold: true; font.pixelSize: 18 }
            }
        }
    Rectangle {
        id: alertBox
        width: 350; height: 60
        anchors.horizontalCenter: parent.horizontalCenter
        y: 100
        color: "#c0392b"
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
        id: combatAlertBox
        width: 250; height: 40
        anchors.centerIn: parent
        y: parent.height / 2 - 50
        color: "#EE1c2227"
        radius: 8
        border.width: 2
        border.color: combatAlertText.color
        visible: false
        z: 200

        Text {
            id: combatAlertText
            anchors.centerIn: parent
            font.bold: true
            font.pixelSize: 14
            color: "white"
        }

        Timer {
            id: combatAlertTimer
            interval: 1500 // Disparaît après 1.5 secondes
            repeat: false
            onTriggered: combatAlertBox.visible = false
        }
    }
    Button {
        id: helpButton
        width: 45; height: 45
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 10
        z: 400
        visible: !inCombat && !inWinScreen && !inTuto // On le cache si le tuto est déjà ouvert

        focusPolicy: Qt.NoFocus

        contentItem: Text {
            text: "🎬"
            font.pixelSize: 22
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        background: Rectangle {
            color: parent.hovered ? "#34495e" : "#2c3e50"
            radius: 8
            border.color: "white"
            border.width: 2
        }

        onClicked: {
            inTuto = true;
            videoPlayer.play();
        }
    }
    // écran tuto avec vidéo
    Rectangle {
        id: tutoOverlay
        anchors.fill: parent
        color: "#F0000000"
        visible: inTuto
        z: 999

        Column {
            anchors.centerIn: parent
            spacing: 25

            Text {
                text: "Tuto"
                color: "#f1c40f"
                font.bold: true
                font.pixelSize: 28
                anchors.horizontalCenter: parent.horizontalCenter
            }

            // Cadre de la Vidéo
            Rectangle {
                width: 640; height: 360
                color: "black"
                border.color: "#3498db"
                border.width: 4
                radius: 5
                clip: true

                VideoOutput {
                    id: videoOut
                    anchors.fill: parent
                    fillMode: VideoOutput.PreserveAspectFit
                }

                MediaPlayer {
                    id: videoPlayer
                    source: "assets/tutocpp.mp4"
                    loops: MediaPlayer.Infinite
                    autoPlay: true
                    videoOutput: videoOut
                    audioOutput: AudioOutput { volume: globalVolume }
                }
            }

            // bouton pour fermer le tuto
            Button {
                id: closeTutoBtn
                anchors.horizontalCenter: parent.horizontalCenter
                width: 250; height: 55

                contentItem: Text {
                text: "Quitter"
                color: "white"
                font.bold: true
                font.pixelSize: 16
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                }

                background: Rectangle {
                    color: parent.down ? "#27ae60" : (parent.hovered ? "#2ecc71" : "#27ae60")
                    radius: 30
                    border.color: "white"
                    border.width: 2
                }

                onClicked: {
                    inTuto = false;
                    videoPlayer.stop();
                    gameArea.forceActiveFocus();
                }
            }
        }
    }
    Rectangle {
        id: winScreen
        anchors.fill: parent
        color: "#E6000000"
        visible: inWinScreen
        z: 999

        Rectangle {
            anchors.centerIn: parent
            width: 450; height: 350
            color: "#1c2227"
            radius: 12
            border.color: "#f1c40f"
            border.width: 5

            Column {
                anchors.centerIn: parent
                spacing: 20

                Text {
                    text: "👑"
                    font.pixelSize: 60
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Text {
                    text: "VICTOIRE TOTALE !"
                    color: "#f1c40f"
                    font.bold: true
                    font.pixelSize: 32
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Text {
                    text: "Le Seigneur Sombre est vaincu.\nLe royaume est enfin en paix !"
                    color: "white"
                    font.pixelSize: 16
                    horizontalAlignment: Text.AlignHCenter
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Rectangle {
                    width: 250; height: 40
                    color: "#000000"
                    radius: 5; border.color: "#f1c40f"; border.width: 1
                    anchors.horizontalCenter: parent.horizontalCenter

                    Text {
                        anchors.centerIn: parent
                        text: "Or restant : " + ObjetPlayer.money + " $"
                        color: "#f1c40f"; font.bold: true; font.pixelSize: 14
                    }
                }

                Item { width: 1; height: 5 }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 15

                    Button {
                        width: 180; height: 50
                        onClicked: {
                            ObjetPlayer.reset();   // remet le joueur à zéro
                            ObjetGameMap.reset();  // remet la carte à zéro
                            inWinScreen = false;   // ferme cet écran
                            gameArea.forceActiveFocus(); // redonne le focus au clavier
                        }

                        contentItem: Text {
                        text: "Nouvelle Partie"; color: "white";
                        font.bold: true; font.pixelSize: 16;
                        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            color: parent.down ? "#145a32" : (parent.hovered ? "#228b22" : "#1e8449")
                            radius: 6; border.color: "#0b4a1c"; border.width: 2
                        }
                    }

                    Button {
                        width: 180; height: 50
                        onClicked: Qt.quit()

                        contentItem: Text {
                        text: "Quitter"; color: "white";
                        font.bold: true; font.pixelSize: 16;
                        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            color: parent.down ? "#601414" : (parent.hovered ? "#a32626" : "#8c1c1c")
                            radius: 6; border.color: "#4a0b0b"; border.width: 2
                        }
                    }
                }
            }
        }
    }
}
