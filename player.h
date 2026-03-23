#ifndef PLAYER_H
#define PLAYER_H
#include <QPoint>
#include <QObject>

class GameMap;

class Player : public QObject
{
    Q_OBJECT
public:
    Q_PROPERTY(QPoint position READ position NOTIFY moved)

    Q_PROPERTY(int money READ money NOTIFY statsChanged)
    Q_PROPERTY(int hp READ hp NOTIFY statsChanged)
    Q_PROPERTY(int maxHp READ maxHp NOTIFY statsChanged)
    Q_PROPERTY(int damage READ damage NOTIFY statsChanged)

    explicit Player(QObject *parent = nullptr);
    QPoint position() const;
    void setMap(GameMap *map);
    Q_INVOKABLE void up();
    Q_INVOKABLE void down();
    Q_INVOKABLE void left();
    Q_INVOKABLE void right();

    Q_INVOKABLE void winBattle(int monsterLevel);
    int money() const { return m_money; }
    int hp() const { return m_hp; }
    int maxHp() const { return m_maxHp; }
    int damage() const { return m_damage; }

private:
    int m_x=45;
    int m_y=86;
    GameMap *m_map = nullptr;
    int m_money = 0;
    int m_maxHp = 100;
    int m_hp = 100;
    int m_damage = 2;
signals:
    void moved();
    void statsChanged();
};

#endif // PLAYER_H
