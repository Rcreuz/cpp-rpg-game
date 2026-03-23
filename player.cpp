#include "player.h"
#include "gamemap.h"
using namespace std;

Player::Player(QObject *parent): QObject{parent}{
}

void Player::setMap(GameMap *map) {
    m_map = map;
}

void Player::up(){
    if (m_map && m_map->isWalkable(m_x, m_y - 1)) {
        m_y--;
        emit moved();
        m_map->checkEncounter(m_x, m_y);
    }
}
void Player::down(){
    if (m_map && m_map->isWalkable(m_x, m_y + 1)) {
        m_y++;
        emit moved();
        m_map->checkEncounter(m_x, m_y);
    }
}
void Player::left(){
    if (m_map && m_map->isWalkable(m_x - 1, m_y)) {
        m_x--;
        emit moved();
        m_map->checkEncounter(m_x, m_y);
    }
}
void Player::right(){
    if (m_map && m_map->isWalkable(m_x + 1, m_y)) {
        m_x++;
        emit moved();
        m_map->checkEncounter(m_x, m_y);
    }
}

void Player::winBattle(int monsterLevel) {
    if (monsterLevel == 1) {
        m_money += 5;
    } else if (monsterLevel == 2) {
        m_money += 10;
        m_maxHp += 5;
    } else if (monsterLevel == 3) {
        m_money += 20;
        m_maxHp += 10;
        m_damage += 1;
    }
    emit statsChanged();
}

QPoint Player::position() const{
    return QPoint(m_x, m_y);
}
