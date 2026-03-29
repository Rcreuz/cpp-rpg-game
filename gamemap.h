#ifndef GAMEMAP_H
#define GAMEMAP_H

#include <QObject>
#include <QVariantList>
#include <vector>
#include <QPoint>
#include <QTimer>

class GameMap : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int buffTimeRemaining READ buffTimeRemaining NOTIFY buffTimeChanged)
public:
    explicit GameMap(QObject *parent = nullptr);

    enum TileType {
        GRASS = 0,
        PATH = 1,
        WATER = 2,
        TREE = 3,
        WALL = 4,
        BUSH = 5,
        GRASS2 = 6,
        WALL2 = 7,
        WALL3 =8,
        WALLT = 9,
        FLOOR = 10,
        ROCK = 11,
        SHOP_ATK = 12,
        SHOP_ITEM = 13,
        BOSS = 99,


    };

    Q_INVOKABLE QVariantList getVisibleTiles(int playerX, int playerY, int radius);
    Q_INVOKABLE bool isWalkable(int x, int y);
    Q_INVOKABLE void checkEncounter(int x, int y);
    Q_INVOKABLE void checkInteraction(int x, int y);
    void activateBuff();
    int buffTimeRemaining() const { return m_buffTimeRemaining; }
    int m_highLevelBuff = false;

private:
    int getTileType(int x, int y);
    std::vector<std::vector<int>> mapData;
    QPoint lastBattlePos = QPoint(-1, -1);
    int bushSteps = 0;
    QTimer *m_buffTimer = nullptr;
    int m_buffTimeRemaining = 0;
private slots:
    void updateBuffTimer();
signals:
    void combat(int monsterLevel);
    void openShop(int shopType);
    void buffTimeChanged();
};

#endif // GAMEMAP_H
