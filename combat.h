#ifndef COMBAT_H
#define COMBAT_H

#include <QObject>
#include <QString>

class Player;

class Combat : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int monsterHp READ monsterHp NOTIFY combatStatsChanged)
    Q_PROPERTY(int monsterMaxHp READ monsterMaxHp NOTIFY combatStatsChanged)
    Q_PROPERTY(QString monsterName READ monsterName NOTIFY combatStatsChanged)
    Q_PROPERTY(bool isPlayerTurn READ isPlayerTurn NOTIFY turnChanged)
    Q_PROPERTY(int monsterDamage READ monsterDamage NOTIFY combatStatsChanged)

public:
    explicit Combat(QObject *parent = nullptr);

    //pour que le combat puisse lire les stats du joueur et le blesser
    void setPlayer(Player *player);

    Q_INVOKABLE void startCombat(int level);
    Q_INVOKABLE void performAttack(int attackIndex);

    int monsterHp() const { return m_monsterHp; }
    int monsterMaxHp() const { return m_monsterMaxHp; }
    int monsterDamage() const;
    QString monsterName() const { return m_monsterName; }
    bool isPlayerTurn() const { return m_isPlayerTurn; }

private:
    Player *m_player = nullptr;
    int m_monsterHp = 0;
    int m_monsterMaxHp = 0;
    QString m_monsterName = "";
    int m_monsterLevel = 1;
    bool m_isPlayerTurn = true;

    void monsterTurn();

signals:
    void combatStatsChanged();
    void combatEnded(bool playerWon);
    void turnChanged();
    void attackMiss(int attackIndex);
};

#endif // COMBAT_H