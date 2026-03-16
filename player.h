#ifndef PLAYER_H
#define PLAYER_H
#include <QPoint>
#include <QObject>


class Player : public QObject
{
    Q_OBJECT
public:
    Q_PROPERTY(QPoint position READ position NOTIFY moved)
    explicit Player(QObject *parent = nullptr);
    QPoint position() const;
    Q_INVOKABLE void up();
    Q_INVOKABLE void down();
    Q_INVOKABLE void left();
    Q_INVOKABLE void right();

private:
    int m_x=0;
    int m_y=0;
signals:
    void moved();
};

#endif // PLAYER_H
