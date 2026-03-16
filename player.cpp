#include "player.h"
#include <bits/stdc++.h>
using namespace std;

Player::Player(QObject *parent): QObject{parent}{
    m_x = 0;
    m_y = 0;
}

void Player::up(){
    m_y--;
    emit moved();
}
void Player::down(){
    m_y++;
    emit moved();
}
void Player::left(){
    m_x--;
    emit moved();
}
void Player::right(){
    m_x++;
    emit moved();
}

QPoint Player::position() const{
    return QPoint(m_x, m_y);
}
