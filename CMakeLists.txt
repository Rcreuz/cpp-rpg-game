cmake_minimum_required(VERSION 3.16)

project(projetcpp VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appprojetcpp
    main.cpp
)

qt_add_qml_module(appprojetcpp
    URI projetcpp
    QML_FILES
        Main.qml
        RESOURCES
        SOURCES player.h player.cpp
        QML_FILES
        SOURCES gamemap.h gamemap.cpp
        resources.qrc
        RESOURCES assets/boss1.png assets/boss2.png assets/boss3.png assets/bush.png assets/door.png assets/floor.png assets/grass_1.png assets/grass_2.png assets/player.png assets/rock.png assets/sand.png assets/wall_1.png assets/wall_2.png assets/wall_3.png assets/wall_top.png assets/water.png
        SOURCES combat.h combat.cpp
        RESOURCES assets/zach.png
        RESOURCES assets/chariz.png
        RESOURCES assets/buizel.png
        RESOURCES assets/empoleon.png
        RESOURCES assets/ash.png assets/monstre1.png
        RESOURCES assets/dragapult.png
        RESOURCES
        RESOURCES assets/bossvert.png
        RESOURCES assets/bossbleu.png
        RESOURCES assets/bossrouge.png
        RESOURCES
        RESOURCES assets/exploration.mp3 assets/victory.mp3
        RESOURCES assets/tutocpp.mp4
        RESOURCES README.md
        RESOURCES assets/battlebackground.png
        RESOURCES assets/ash1.png
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(appprojetcpp PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appprojetcpp
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appprojetcpp
    PRIVATE Qt6::Quick
)

include(GNUInstallDirs)
install(TARGETS appprojetcpp
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
