#include "combat.h"
#include "player.h"
#include <QTimer>
#include <cstdlib>


Combat::Combat(QObject *parent) : QObject{parent} {}

void Combat::setPlayer(Player *player) { m_player = player; }

void Combat::startCombat(int level) {
    m_monsterLevel = level;
    if (level == 1) { m_monsterName = "Mustébouée"; m_monsterMaxHp = 30; }
    else if (level == 2) { m_monsterName = "Racaillou"; m_monsterMaxHp = 75; }
    else { m_monsterName = "Lanssorien"; m_monsterMaxHp = 150; }

    if (level == 4) {
        m_monsterName = "Garde Gauche"; m_monsterMaxHp = 300;
    } else if (level == 5) {
        m_monsterName = "Garde Droit"; m_monsterMaxHp = 300;
    } else if (level == 6) {
        m_monsterName = "BOSS"; m_monsterMaxHp = 500;
    }

    m_monsterHp = m_monsterMaxHp;
    m_isPlayerTurn = true;
    emit combatStatsChanged();
    emit turnChanged();
}

void Combat::performAttack(int attackIndex) {
    if (!m_player || !m_isPlayerTurn) return;

    if (!m_player->useAttack(attackIndex)) {
        return;
    }

    int dmg = 0;
    int roll = std::rand() % 100;
    if (attackIndex == 1) dmg = m_player->damage();
    else if (attackIndex == 2) dmg = (m_player->damage() + 25)*(roll>5);
    else if (attackIndex == 3) dmg = (m_player->damage() + 50)*(roll>10);
    else if (attackIndex == 4) dmg = (m_player->damage() + 100)*(roll>15);

    int roll2 = std::rand() % 100;
    if (m_monsterLevel == 1) dmg = dmg*(roll2>2);
    else if (m_monsterLevel == 2) dmg = dmg*(roll2>5);
    else if (m_monsterLevel == 3) dmg = dmg*(roll2>10);
    else if (m_monsterLevel == 4 || m_monsterLevel == 5) dmg = dmg*(roll2>15);
    else if (m_monsterLevel == 6) dmg = dmg*(roll2>20);

    if (dmg == 0) emit attackMiss(attackIndex);

    m_monsterHp -= dmg;
    if (m_monsterHp < 0) m_monsterHp = 0;
    emit combatStatsChanged();

    if (m_monsterHp == 0) {
        m_player->winBattle(m_monsterLevel);
        emit combatEnded(true);
        return;
    }

    m_isPlayerTurn = false;
    emit turnChanged();

    QTimer::singleShot(1000, this, &Combat::monsterTurn);
}

void Combat::monsterTurn() {
    if (!m_player || m_monsterHp <= 0) return;

    int dmg = monsterDamage();
    int roll = std::rand() % 100;

    // 5% de chance que le monstre rate son attaque
    int missChance = m_player->hasEvasionBuff() ? 30 : 5;

    if (roll < missChance) {
        dmg = 0;
    }

    if (dmg == 0) {
        // le monstre rate
        emit attackMiss(0);
    } else {
        // le monstre touche
        m_player->takeDamage(dmg);
    }

    if (m_player->hp() == 0) {
        m_player->die();
        emit combatEnded(false);
    } else {
        m_isPlayerTurn = true;
        emit turnChanged();
    }
}

int Combat::monsterDamage() const {
    if (m_monsterLevel == 1) return 5;
    if (m_monsterLevel == 2) return 15;
    if (m_monsterLevel == 3) return 30;
    if (m_monsterLevel == 4 || m_monsterLevel == 5) return 55;
    if (m_monsterLevel == 6) return 100;
    return 0;
}