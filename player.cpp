#include "player.h"
#include "gamemap.h"
using namespace std;

Player::Player(QObject *parent): QObject{parent}{
}

void Player::setMap(GameMap *map) {
    m_map = map;
}

void Player::up(){
    m_map->checkInteraction(m_x, m_y - 1);
    if (m_map && m_map->isWalkable(m_x, m_y - 1)) {
        m_y--;
        emit moved();
        m_map->checkEncounter(m_x, m_y);
    }
}
void Player::down(){
    m_map->checkInteraction(m_x, m_y + 1);
    if (m_map && m_map->isWalkable(m_x, m_y + 1)) {
        m_y++;
        emit moved();
        m_map->checkEncounter(m_x, m_y);
    }
}
void Player::left(){
    m_map->checkInteraction(m_x-1, m_y);
    if (m_map && m_map->isWalkable(m_x - 1, m_y)) {
        m_x--;
        emit moved();
        m_map->checkEncounter(m_x, m_y);
    }
}
void Player::right(){
    m_map->checkInteraction(m_x+1, m_y);
    if (m_map && m_map->isWalkable(m_x + 1, m_y)) {
        m_x++;
        emit moved();
        m_map->checkEncounter(m_x, m_y);
    }
}

void Player::winBattle(int monsterLevel) {
    if (monsterLevel == 1) {
        m_money += 15;
    } else if (monsterLevel == 2) {
        m_money += 30;
        m_maxHp += 5;
    } else if (monsterLevel == 3) {
        m_money += 60;
        m_maxHp += 25;
        m_damage += 5;
    } else if (monsterLevel == 4 || monsterLevel == 5) {
        m_money += 100;
        m_maxHp += 30;
        m_damage += 15;
    }

    emit statsChanged();
}

QPoint Player::position() const{
    return QPoint(m_x, m_y);
}

void Player::heal(int amount) {
    m_hp += amount;
    if (m_hp > m_maxHp) m_hp = m_maxHp;
    emit statsChanged();
}

void Player::takeDamage(int amount) {
    m_hp -= amount;
    if (m_hp < 0) m_hp = 0;
    emit statsChanged();
}

void Player::die() {
    m_money /= 2; // on perd la moitié de l'or
    m_hp = m_maxHp; // on ressuscite full HP
    m_x = 45;
    m_y = 86;
    m_map->playerdie();


    emit moved();
    emit statsChanged();
}

bool Player::useAttack(int index) {
    if (index == 1) return true; //attaque de base on peut l'utiliser à l'infini
    if (index == 2 && m_atk2Uses > 0) { m_atk2Uses--; emit statsChanged(); return true; }
    if (index == 3 && m_atk3Uses > 0) { m_atk3Uses--; emit statsChanged(); return true; }
    if (index == 4 && m_atk4Uses > 0) { m_atk4Uses--; emit statsChanged(); return true; }
    return false;
}

void Player::buyAttack(int index) {
    int cost = (index == 2) ? 25 : ((index == 3) ? 50 : 300);
    if (m_money >= cost) {
        m_money -= cost;
        if (index == 2) m_atk2Uses += 5; // achete 5 charges
        if (index == 3) m_atk3Uses += 3; // achete 3 charges
        if (index == 4) m_atk4Uses += 1; // achete 1 charge
        emit statsChanged();
    }
}

void Player::buyHeal() {
    if (m_money >= 5 && m_hp < m_maxHp) {
        m_money -= 5;
        m_hp = min(m_hp+50,m_maxHp);
        emit statsChanged();
    }
}

void Player::buyBuff() {
    if (m_money >= 100) {
        m_money -= 100;
        m_map->activateBuff();
        emit statsChanged();
    }
}

void Player::buyEvasionBuff() {
    if (m_money >= 500) {
        m_money -= 500;
        if (m_map) m_map->activateEvasionBuff();
        emit statsChanged();
    }
}

bool Player::hasEvasionBuff() const {
    if (m_map) return m_map->isEvasionActive();
    return false;
}

void Player::reset() {
    m_maxHp = 100;
    m_hp = 100;
    m_damage = 10;
    m_money = 0;
    m_atk2Uses = 0;
    m_atk3Uses = 0;
    m_atk4Uses = 0;
    m_x = 45;
    m_y = 86;
    emit statsChanged();
    emit moved();
}