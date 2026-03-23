#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "player.h"
#include "gamemap.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    Player P;
    GameMap Map;
    P.setMap(&Map);

    QQmlApplicationEngine engine;
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.rootContext()->setContextProperty("ObjetPlayer", &P);
    engine.rootContext()->setContextProperty("ObjetGameMap", &Map);
    engine.loadFromModule("projetcpp", "Main");



    return app.exec();
}
