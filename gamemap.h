#ifndef GAMEMAP_H
#define GAMEMAP_H

#include <QObject>

class GameMap : public QObject
{
    Q_OBJECT
public:
    explicit GameMap(QObject *parent = nullptr);
    enum TileType {
        EMPTY = 0,
        WALL = 1,
        TREE = 2,
        BUSH = 3,
        BUSH_MONSTER = 4,
    };

signals:
};

#endif // GAMEMAP_H
