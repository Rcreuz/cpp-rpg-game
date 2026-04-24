#ifndef GAMEMAP_H
#define GAMEMAP_H

#include <QObject>
#include <QVariantList>
#include <vector>
#include <QPoint>
#include <QTimer>
#include <QString>

class GameMap : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int buffTimeRemaining READ buffTimeRemaining NOTIFY buffTimeChanged)
    Q_PROPERTY(int evasionTimeRemaining READ evasionTimeRemaining NOTIFY evasionTimeChanged)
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
        BOSS1 = 98,
        BOSS2 = 99,
        BOSS3 = 100,


    };

    Q_INVOKABLE QVariantList getVisibleTiles(int playerX, int playerY, int radius);
    Q_INVOKABLE bool isWalkable(int x, int y);
    Q_INVOKABLE void checkEncounter(int x, int y);
    Q_INVOKABLE void checkInteraction(int x, int y);
    Q_INVOKABLE void defeatBoss(int level);
    Q_INVOKABLE void reset();

    void activateBuff();
    int buffTimeRemaining() const { return m_buffTimeRemaining; }
    void playerdie();

    void activateEvasionBuff();
    int evasionTimeRemaining() const { return m_evasionTimeRemaining; }
    bool isEvasionActive() const { return m_evasionBuff; }

private:
    int getTileType(int x, int y);
    std::vector<std::vector<int>> mapData;
    QPoint lastBattlePos = QPoint(-1, -1);
    int bushSteps = 0;
    QTimer *m_buffTimer = nullptr;
    int m_buffTimeRemaining = 0;
    int m_highLevelBuff = false;

    bool m_evasionBuff = false;
    int m_evasionTimeRemaining = 0;

    bool m_boss1Defeated = false;
    bool m_boss2Defeated = false;
private slots:
    void updateBuffTimer();

signals:
    void combat(int monsterLevel);
    void openShop(int shopType);
    void buffTimeChanged();
    void evasionTimeChanged();
    void showMessage(QString text);
    void winscreen();
};

#endif // GAMEMAP_H
