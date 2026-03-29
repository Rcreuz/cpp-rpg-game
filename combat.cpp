#include "combat.h"
#include "player.h"
#include <QTimer>

Combat::Combat(QObject *parent) : QObject{parent} {}

void Combat::setPlayer(Player *player) { m_player = player; }

void Combat::startCombat(int level) {
    m_monsterLevel = level;
    if (level == 1) { m_monsterName = "Slime Bleu"; m_monsterMaxHp = 30; }
    else if (level == 2) { m_monsterName = "Slime Rouge"; m_monsterMaxHp = 60; }
    else { m_monsterName = "Roi Slime"; m_monsterMaxHp = 150; }

    if (level == 4) {
        m_monsterName = "Garde Gauche"; m_monsterMaxHp = 200;
    } else if (level == 5) {
        m_monsterName = "Garde Droit"; m_monsterMaxHp = 200;
    } else if (level == 6) {
        m_monsterName = "Seigneur Sombre"; m_monsterMaxHp = 400;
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
    if (attackIndex == 1) dmg = m_player->damage();
    else if (attackIndex == 2) dmg = m_player->damage() + 5;
    else if (attackIndex == 3) { m_player->heal(20); dmg = 0; }
    else if (attackIndex == 4) dmg = m_player->damage() * 2;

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

    m_player->takeDamage(monsterDamage());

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