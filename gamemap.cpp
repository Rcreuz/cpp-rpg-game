#include "gamemap.h"
#include <QVariantMap>
#include <cstdlib> //c'est pour avoir rand()
#include <QTimer>


GameMap::GameMap(QObject *parent) : QObject{parent} {
    int width = 90;
    int height = 90;

    mapData = std::vector<std::vector<int>>(height, std::vector<int>(width, GRASS));

    for (int i = 0; i < width; ++i) {
        for (int j = 0; j < height; ++j){
            int roll = std::rand() % 100;
            if(roll<=2) mapData[j][i] = GRASS2;
            else if (roll<=3) mapData[j][i] = ROCK;
        }
    }


    //Bordures
    for (int i = 0; i < width; ++i) {
        mapData[0][i] = TREE; mapData[1][i] = TREE;
        mapData[height - 1][i] = TREE; mapData[height - 2][i] = TREE;
    }
    for (int j = 0; j < height; ++j) {
        mapData[j][0] = TREE; mapData[j][1] = TREE;
        mapData[j][width - 1] = TREE; mapData[j][width - 2] = TREE;
    }

    //Château
    for (int y = 2; y <= 18; ++y) {
        for (int x = 30; x <= 60; ++x) mapData[y][x] = WALLT;
    }

    for (int x = 31; x <= 59; ++x) {int roll = std::rand() % 100; if(roll>25) mapData[2][x] = WALL; else if(roll>7) mapData[2][x]= WALL2; else mapData[2][x]=WALL3;}


    for (int x = 30; x <= 60; ++x) {mapData[18][x] = WALL;
    }

    //sol
    for (int y = 3; y <= 17; ++y) {
        for (int x = 31; x <= 59; ++x) mapData[y][x] = FLOOR;
    }

    for (int x = 43; x <= 47; ++x) mapData[18][x] = FLOOR;

    //boss
    mapData[10][35] = BOSS1; // Au milieu à gauche
    mapData[10][55] = BOSS2; // Au milieu à droite
    mapData[5][45] = BOSS3;  // Tout en haut au centre

    //chemin principal
    for (int y = 19; y < height - 2; ++y) {
        for (int x = 43; x <= 47; ++x) mapData[y][x] = PATH;
    }

    //eau
    for (int y = 21; y <= 27; ++y) {
        for (int x = 6; x < width - 6; ++x) {
            if (x < 43 || x > 47) mapData[y][x] = WATER;
        }
    }

    //bush
    for (int y = 31; y <= 38; ++y) {
        for (int x = 15; x <= 35; ++x) mapData[y][x] = BUSH;
        for (int x = 55; x <= 75; ++x) mapData[y][x] = BUSH;
    }

    //commerce
    for (int y = 42; y <= 48; ++y) {
        for (int x = 15; x <= 29; ++x) mapData[y][x] = WALL;
        for (int x = 61; x <= 75; ++x) mapData[y][x] = WALL;
    }

    for (int y = 43; y <= 47; ++y) {
        for (int x = 16; x <= 28; ++x) mapData[y][x] = FLOOR;
        for (int x = 62; x <= 74; ++x) mapData[y][x] = FLOOR;
    }

    mapData[44][22] = SHOP_ATK;  // Vendeur de gauche
    mapData[44][68] = SHOP_ITEM; // Vendeur de droite

    for (int y = 42; y <= 47; ++y) {
        mapData[y][15] = WALLT;
        mapData[y][29] = WALLT;
        mapData[y][61] = WALLT;
        mapData[y][75] = WALLT;
    }

    for (int y = 44; y <= 46; ++y) {
        mapData[y][29] = FLOOR;
        mapData[y][61] = FLOOR;
    }

    mapData[43][29] = WALL;
    mapData[43][61] = WALL;

    //chemins secondaires
    for (int y = 44; y <= 46; ++y) {
        for (int x = 30; x <= 42; ++x) mapData[y][x] = PATH;
        for (int x = 48; x <= 60; ++x) mapData[y][x] = PATH;
    }

    //bush
    for (int y = 55; y <= 75; ++y) {
        for (int x = 9; x <= 30; ++x) mapData[y][x] = BUSH;
        for (int x = 60; x <= 81; ++x) mapData[y][x] = BUSH;
    }
    m_buffTimer = new QTimer(this);
    connect(m_buffTimer, &QTimer::timeout, this, &GameMap::updateBuffTimer);
}

int GameMap::getTileType(int x, int y) {
    if (y < 0 || y >= mapData.size() || x < 0 || x >= mapData[0].size()) return TREE;
    return mapData[y][x];
}

QVariantList GameMap::getVisibleTiles(int playerX, int playerY, int radius) {
    QVariantList tiles;
    for (int x = playerX - radius; x <= playerX + radius; ++x) {
        for (int y = playerY - radius; y <= playerY + radius; ++y) {
            QVariantMap tile;
            tile["x"] = x; tile["y"] = y; tile["type"] = getTileType(x, y);
            tiles.append(tile);
        }
    }
    return tiles;
}

bool GameMap::isWalkable(int x, int y) {
    int type = getTileType(x, y);
    return (type == GRASS || type == PATH || type == BUSH || type == FLOOR || type == GRASS2 || type == BOSS1 || type == BOSS2 || type == BOSS3);
}

void GameMap::activateBuff() {
    m_highLevelBuff = true;
    m_buffTimeRemaining = 60; // 60 secondes de buff
    m_buffTimer->start(1000); // le timer tic toutes les 1000 millisecondes
    emit buffTimeChanged();
}

void GameMap::updateBuffTimer() {
    // Le buff de l'appât
    if (m_buffTimeRemaining > 0) {
        m_buffTimeRemaining--;
        emit buffTimeChanged();
    } else {
        m_highLevelBuff = false;
    }

    // le buff effet troublant
    if (m_evasionTimeRemaining > 0) {
        m_evasionTimeRemaining--;
        emit evasionTimeChanged();
    } else {
        m_evasionBuff = false;
    }

    // On coupe le moteur si plus aucun buff n'est actif
    if (m_buffTimeRemaining <= 0 && m_evasionTimeRemaining <= 0) {
        m_buffTimer->stop();
    }
}

void GameMap::activateEvasionBuff() {
    m_evasionBuff = true;
    m_evasionTimeRemaining = 60; // Dure 60 secondes
    if (!m_buffTimer->isActive()) m_buffTimer->start(1000);
    emit evasionTimeChanged();
}

void GameMap::checkEncounter(int x, int y) {
    int tile = getTileType(x, y);
    if (tile == BOSS1) {
        emit combat(4);
        return;
    }
    else if (tile == BOSS2) {
        emit combat(5);
        return;
    }
    else if (tile == BOSS3) {
        if (!m_boss1Defeated || !m_boss2Defeated) {
            emit showMessage("Le Boss Final vous observe... \nBattez d'abord ses 2 gardes !");
            return;
        } else {
            emit combat(6);
            return;
        }
    }
    if (getTileType(x, y) == BUSH) {
        bushSteps++;

        if (QPoint(x, y) == lastBattlePos && bushSteps < 20) {
            return;
        }

        //5% de chance de déclencher un combat
        int roll = std::rand() % 100;
        if (roll < 5) {
            lastBattlePos = QPoint(x, y); //On mémorise ce bush
            bushSteps = 0; //On remet le compteur à zéro

            //Tirage du niveau du monstre
            int monsterRoll = std::rand() % 100;
            int level = 1;

            if (m_highLevelBuff) {
                // avec appât : 50% de chance d'avoir un Niv 3
                if (monsterRoll >= 50) {
                    level = 3; // 50% à 99% (50% de chance)
                }
                else if (monsterRoll >= 20) {
                    level = 2; // 20% à 49% (30% de chance)
                }
                else {
                    level = 1; // 0% à 19% (20% de chance)
                }
            } else {
                // SANS L'APPÂT : Seulement 10% de chance d'avoir un Niv 3
                if (monsterRoll >= 90) {
                    level = 3; // 90% à 99% (10% de chance)
                }
                else if (monsterRoll >= 70) {
                    level = 2; // 70% à 89% (20% de chance)
                }
                else {
                    level = 1; // 0% à 69% (70% de chance)
                }
            }

            emit combat(level);
        }
    }
}
void GameMap::checkInteraction(int x, int y) {
    int tile = getTileType(x, y);
    if (tile == SHOP_ATK) emit openShop(1);
    if (tile == SHOP_ITEM) emit openShop(2);
}

void GameMap::defeatBoss(int level) {
    if (level == 4) {
        m_boss1Defeated = true;
        mapData[10][35] = FLOOR;
    }
    else if (level == 5) {
        m_boss2Defeated = true;
        mapData[10][55] = FLOOR;
    }
    else if (level == 6) {
        mapData[5][45] = FLOOR;
        emit winscreen();
    }
}

void GameMap::playerdie() {
    m_boss1Defeated = false;
    m_boss2Defeated = false;

    mapData[10][35] = BOSS1;
    mapData[10][55] = BOSS2;

    m_highLevelBuff = false;
    m_buffTimeRemaining = 0;

    m_evasionBuff = false;
    m_evasionTimeRemaining = 0;

    if(m_buffTimer && m_buffTimer->isActive()) {
        m_buffTimer->stop();
    }

    emit buffTimeChanged();
    emit evasionTimeChanged();
}

void GameMap::reset() {
    m_boss1Defeated = false;
    m_boss2Defeated = false;

    // On remet les Boss sur la carte
    mapData[10][35] = BOSS1;
    mapData[10][53] = BOSS2;
    mapData[5][44] = BOSS3;

    // Si un buff était en cours, on l'arrête
    m_highLevelBuff = false;
    m_buffTimeRemaining = 0;
    m_evasionBuff = false;
    m_evasionTimeRemaining = 0;
    if(m_buffTimer) m_buffTimer->stop();
    emit buffTimeChanged();
}
