#ifndef GAMEMAP_H
#define GAMEMAP_H

#include <QObject>
#include <QVariantList>
#include <vector>
#include <QPoint>

class GameMap : public QObject
{
    Q_OBJECT
public:
    explicit GameMap(QObject *parent = nullptr);

    enum TileType {
        GRASS = 0,
        PATH = 1,
        WATER = 2,
        TREE = 3,
        WALL = 4,
        BUSH = 5
    };

    Q_INVOKABLE QVariantList getVisibleTiles(int playerX, int playerY, int radius);
    Q_INVOKABLE bool isWalkable(int x, int y);
    Q_INVOKABLE void checkEncounter(int x, int y);

private:
    int getTileType(int x, int y);
    std::vector<std::vector<int>> mapData;
    QPoint lastBattlePos = QPoint(-1, -1);
    int bushSteps = 0;
signals:
    void combat(int monsterLevel);
};

#endif // GAMEMAP_H
