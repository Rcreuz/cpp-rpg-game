#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QLoggingCategory>
#include "player.h"
#include "gamemap.h"
#include "combat.h"

int main(int argc, char *argv[])
{
    QLoggingCategory::setFilterRules(QStringLiteral("qt.multimedia.ffmpeg.*=false\nqt.multimedia.*=false"));

    QGuiApplication app(argc, argv);
    Player P;
    GameMap Map;
    Combat combatLogic;
    P.setMap(&Map);
    combatLogic.setPlayer(&P);

    QQmlApplicationEngine engine;
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.rootContext()->setContextProperty("ObjetPlayer", &P);
    engine.rootContext()->setContextProperty("ObjetGameMap", &Map);
    engine.rootContext()->setContextProperty("ObjetCombat", &combatLogic);
    engine.loadFromModule("projetcpp", "Main");



    return app.exec();
}
