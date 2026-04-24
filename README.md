# Le Fléau du Seigneur Sombre

Un jeu de rôle 2D développé en **C++** et **Qt 6 / QML**. 

Incarnez un héros invoqué pour libérer le royaume en terrassant le Seigneur Sombre. Explorez la carte, affrontez des monstres aléatoires dans les hautes herbes pour gagner de l'expérience, gérez votre or et préparez-vous pour l'affrontement final contre les Gardes et le Boss final !

---

<font color="red"> Jeu fait par Marion Rayane (Rcreuz sur github) et Seifeddine Said </font>

---

## Sommaire
- [Le But du Jeu](#-le-but-du-jeu)
- [Fonctionnalités et Gameplay](#-fonctionnalités-et-gameplay)
- [Architecture Technique](#-architecture-technique)
- [Structure du Code](#-structure-du-code)
- [Installation et Compilation](#-installation-et-compilation)
- [Contrôles](#-contrôles)
- [Astuces pour les Tests](#-astuces-pour-les-tests)

---

## Le But du Jeu

Le joueur débute sa quête sans équipement (Niveau de base : 100 HP, 10 Dégâts). Pour atteindre et vaincre le Seigneur Sombre, il doit :
1. **S'entraîner (Farming) :** Se déplacer dans les buissons pour déclencher des combats aléatoires (5% de chance par pas).
2. **Gagner en puissance :** Vaincre des monstres (Mustébouée, Racaillou, Lanssorien) permet de récolter de l'or, d'augmenter ses HP maximums et d'améliorer ses dégâts de base.
3. **S'équiper (Shops) :** Utiliser l'or auprès de l'Armurier pour acheter des attaques à charges limitées, et chez l'Apothicaire pour se soigner ou acheter des enchantements temporaires.
4. **Vaincre les Boss :** Éliminer le Garde Gauche et le Garde Droit (Niv. 4 et 5) pour déverrouiller l'accès au Seigneur Sombre (Niv. 6).

*(Attention : En cas de mort, le joueur ressuscite au point de départ mais perd la moitié de son or et l'avancée sur les boss est réinitialisée.)*

---

## Fonctionnalités et Gameplay

* **Combat Tactique (RNG) :** Système au tour par tour. Les attaques ont des probabilités d'échec proportionnelles à leur puissance (Coup Lourd 5%, Frappe Magique 10%, Ultime 15%). Les monstres ont également des chances variables de rater leurs attaques selon leur niveau.
* **Économie Dynamique :**  
  * **Armurier :** Coup Lourd (25$), Attaque Magique (50$), Frappe Ultime (300$).
  * **Apothicaire :** Potion de soin 50 PV (5$), Appât (100$), Effet Troublant (500$).
* **Buffs en Temps Réel :** 
    * **Appât (1 min) :** Augmente drastiquement les chances de rencontrer des monstres de Niveau 3 (de 10% à 50%) pour farmer l'or et les HP et les dégats plus vite.
    * **Effet Troublant (1 min) :** Augmente les chances d'esquiver les attaques ennemies à 30% (au lieu de 5%).
* **Immersion Multimédia :** Tutoriel vidéo intégré au lancement, musique d'exploration continue et musique de victoire.

---

## Architecture Technique et Logique du Jeu

Le moteur du jeu (logique, mathématiques, gestion de la mémoire) est entièrement codé en **C++**, tandis que le rendu graphique et l'UX sont délégués au moteur **Qt Quick / QML**.

### 1. Le Back-End C++ (Logique Métier et Algorithmes)

Le cœur du jeu est divisé en trois classes majeures, instanciées dans le `main.cpp` et injectées dans le moteur QML via `setContextProperty`.

#### Génération et Gestion de l'Environnement (`GameMap`)
* **Structure de Données :** La carte est une matrice 2D (`std::vector<std::vector<int>>`) de 90x90 tuiles. Chaque entier correspond à un type de bloc (Ex: `0` = Herbe, `4` = Mur, `98` = Boss 1).
* **Génération Hybride :** Le fond de la carte est généré de manière pseudo-procédurale (tirage aléatoire pour placer des rochers et des herbes hautes via `std::rand()`), tandis que les éléments vitaux (Château, Boss, Rivières, Boutiques) sont placés de manière hardcodé (coordonnées fixes) pour garantir une map cohérente.
* **Système de Collisions :** La fonction `isWalkable(x, y)` vérifie le type de tuile avant chaque déplacement. L'eau et les murs bloquent le joueur, tandis que les sols et les buissons l'autorisent.
* **Moteur de Rencontres (RNG) :** À chaque pas dans un buisson (`BUSH`), une probabilité de **5%** détermine si un combat se lance. Puis un second tirage aléatoire détermine si on tombe contre un monstre de niveau 1, 2 ou 3.
* **Modificateurs de Probabilités :** Si le buff "Appât" est actif, l'algorithme modifie les tranches du tirage aléatoire, faisant passer les chances d'affronter un monstre de Niveau 3 de **10% à 50%**.

#### Résolution des Combats (`Combat`)
* **Tour à tour :** Le combat est un système au tour par tour géré par un booléen (`m_isPlayerTurn`). Le tour du monstre est exécuté de manière ralentie via un `QTimer::singleShot(1000, ...)`, simulant un délai de réflexion d'une seconde avant la contre-attaque du monstre, laissant au joueur le temps de lire l'interface.
* **Algorithme de Dégâts et d'Échecs :** Les attaques du joueur utilisent des modificateurs de RNG. Par exemple, l'attaque "Lourd" ajoute +25 de dégâts, mais possède un modificateur d'échec (`roll > 5`). Plus l'attaque est puissante, plus la probabilité de rater (miss) est élevée. Le niveau du monstre influence également sa capacité à "esquiver" ces attaques.
* **L'Effet Troublant :** Si le joueur a acheté ce buff, la logique du tour du monstre est altérée : ses chances de rater son attaque passent brutalement de **5% à 30%**.

#### Économie et Cycle de Vie (`Player`)
* **Gestion des Ressources :** La classe encapsule les statistiques vitales et l'économie du joueur. L'utilisation des attaques (2, 3, 4) vérifie les stocks via `useAttack()`. Si le stock est à zéro, l'attaque est annulée en amont.
* **Pénalité de Mort :** Si les HP du joueur tombent à 0, la fonction `die()` est appelée. L'algorithme divise son or par deux (`m_money /= 2`), réinitialise ses HP, détruit les buffs actifs et le téléporte à son point d'apparition initial (X: 45, Y: 86). La carte fait respawn les gardes vaincus.


### 2. Le Front-End QML (Moteur de Rendu et Interactivité)

Le C++ ne dessine rien. Il se contente d'émettre des signaux (Ex: `emit moved()`, `emit combatEnded()`). Le QML intercepte ces signaux pour mettre à jour l'interface dynamiquement.

* **La "Caméra" Dynamique (Viewport) :** Au lieu de dessiner toute la carte (ce qui ferait s'effondrer les performances), le composant `Repeater` du QML ne demande au C++ que les tuiles situées dans un rayon de 10 cases autour du joueur (`getVisibleTiles`). Leurs coordonnées visuelles (X, Y) sont calculées mathématiquement en temps réel en fonction de la position `ObjetPlayer.position.x/y` pour créer un effet de caméra centrée.
* **Gestion du Focus (Contrôles) :** Les déplacements sont gérés par un `Timer` déclenché par les événements `Keys.onPressed` (ZQSD / Flèches). 
* **State Machine Visuelle :** L'interface utilise des booléens (`inCombat`, `inShopAtk`, `inTuto`) liés dynamiquement aux propriétés `visible` et `opacity` des objets. Lorsqu'un menu ou le tutoriel s'ouvre, le QML bloque les mouvements en appelant explicitement `gameArea.forceActiveFocus()` ou en passant les variables de déplacement à `false`.
* **Binding et Réactivité :** Toutes les variables vitales (`hp`, `maxHp`, `money`, `atk2Uses`) sont déclarées avec `Q_PROPERTY` et le tag `NOTIFY` en C++. Ainsi, lorsqu'un soin est acheté, le QML détecte le signal C++ et met à jour instantanément la barre de vie et l'affichage des pièces d'or, avec une animation visuelle (`Behavior on width`).
---

## 📁 Structure du Code

```text
📂 Projet_RPG_Cpp
 ┣ 📂 assets/              # Textures de la carte, sprites des persos/monstres, audio, vidéo
 ┣ 📜 CMakeLists.txt       # Configuration de la compilation
 ┣ 📜 main.cpp             # Point d'entrée, Context QML
 ┣ 📜 Main.qml             # Interface graphique complète et événements clavier
 ┣ 📜 resources.qrc        # Indexation des ressources pour l'exécutable
 ┣ 📜 player.h / .cpp      # Entité Joueur et gestion d'inventaire
 ┣ 📜 gamemap.h / .cpp     # Génération procédurale, collisions, et Timers
 ┗ 📜 combat.h / .cpp      # Résolution algorithmique des combats

```

---

##  Installation et Compilation

### Prérequis
* **Compilateur :** C++17 minimum.
* **Framework :** Qt 6 (incluant les modules `QtQml`, `QtQuick`, et `QtMultimedia`).
* **Build System :** CMake.

### Instructions via Qt Creator
1. **Clonage :** Clonez ce dépôt sur votre machine locale.
2. **Ouverture :** Ouvrez le fichier `CMakeLists.txt` avec Qt Creator.
3. **Configuration :** Configurez le projet en choisissant votre kit d'environnement (ex: *Desktop Qt 6.x*).
4. **Génération :** Cliquez sur **Exécuter CMake** (*Run CMake*) pour générer les fichiers nécessaires.
5. **Lancement :** Compilez et lancez l'application.

---

## Contrôles


| Action | Contrôle |
| :--- | :--- |
| **Déplacement** | `Z`, `Q`, `S`, `D` ou `Flèches directionnelles` |
| **Sélections (Combat, Boutiques)** | `Clic Gauche` (Souris) |
| **Afficher les Infos Objets** | Bouton `i` dans les boutiques |
| **Revoir le tutoriel** | Bouton 🎬 (Haut-Gauche) |

---

## Astuces pour les Tests

Pour tester rapidement l'intégralité du contenu (Boss finaux, toutes les boutiques, cinématique de victoire) sans passer par la phase de farming, vous pouvez modifier les statistiques de départ :

1. Ouvrez le fichier `player.h`.
2. Modifiez les valeurs par défaut dans la section `private` :
   * Passez `m_money` à `10000` (pour acheter tous les objets et buffs immédiatement).
   * Passez `m_damage` à `1000` (pour vaincre n'importe quel monstre ou boss en un seul coup).
3. Enregistrez et recompilez le projet.

> **Note :** Pensez à remettre les valeurs d'origine (`m_money = 0` et `m_damage = 10`) pour une expérience de jeu normale.

---

