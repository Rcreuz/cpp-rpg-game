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

    void heal(int amount);
    void takeDamage(int amount);
    void die();

    Q_PROPERTY(int atk2Uses READ atk2Uses NOTIFY statsChanged)
    Q_PROPERTY(int atk3Uses READ atk3Uses NOTIFY statsChanged)
    Q_PROPERTY(int atk4Uses READ atk4Uses NOTIFY statsChanged)

    Q_INVOKABLE void buyAttack(int index);
    Q_INVOKABLE void buyHeal();
    Q_INVOKABLE void buyBuff();
    Q_INVOKABLE void reset();
    Q_INVOKABLE void buyEvasionBuff();

    bool hasEvasionBuff() const; // Permettra au combat de vérifier si on a le buff

    bool useAttack(int index); // on vérif si on a le droit d'attaquer

    int atk2Uses() const { return m_atk2Uses; }
    int atk3Uses() const { return m_atk3Uses; }
    int atk4Uses() const { return m_atk4Uses; }

private:
    int m_x=45;
    int m_y=86;
    GameMap *m_map = nullptr;
    int m_money = 0;
    int m_maxHp = 100;
    int m_hp = 100;
    int m_damage = 10;
    int m_atk2Uses = 0; // au début on a que l'attaque par défaut
    int m_atk3Uses = 0;
    int m_atk4Uses = 0;
signals:
    void moved();
    void statsChanged();
};

#endif // PLAYER_H
