# Rick and morty Index

> Application Flutter pour les fans de Rick and Morty : elle permet de parcourir les personnages et les lieux de la série, de consulter leurs fiches détaillées et de garder ses personnages favoris sous la main.

## Auteur

| Nom     | Prénom | Compte GitHub |
| ------- | ------ | ------------- |
| Sileber | Yannis | @yann97one    |

## Présentation

**Problème ou besoin :** L'univers de Rick and Morty compte plus de 800 personnages, lieux et épisodes, difficiles à parcourir et à retrouver. L'application permet d'explorer facilement ces données, de rechercher un personnage et de garder ses préférés sous la main.

**Utilisateurs visés :** Les fans de la série, du curieux qui découvre l'univers au passionné qui cherche une information précise (origine d'un personnage, résidents d'un lieu, etc.), sur téléphone comme sur écran plus large.

**Fonctionnalités principales :**

- Parcourir la liste paginée des personnages et rechercher par nom, avec filtre par statut (vivant, mort, inconnu)
- Consulter la fiche détaillée d'un personnage (image, espèce, origine, épisodes) et naviguer vers les lieux associés
- Gérer une liste de favoris partagée entre les écrans
- Explorer les lieux et leurs résidents

## Captures d'écran

| [Écran 1]                                 | [Écran 2]                                 | [Écran 3]                                 |
| ----------------------------------------- | ----------------------------------------- | ----------------------------------------- |
| ![[Écran 1]](docs/captures/[fichier].png) | ![[Écran 2]](docs/captures/[fichier].png) | ![[Écran 3]](docs/captures/[fichier].png) |

## Écrans

## Écrans

| Écran                 | Rôle                                                                                 | Fichier                                    |
| --------------------- | ------------------------------------------------------------------------------------ | ------------------------------------------ |
| Accueil / Personnages | Liste paginée des personnages, recherche par nom et filtre par statut                | `lib/screens/characters_screen.dart`       |
| Détail personnage     | Fiche complète d'un personnage (image, espèce, origine, épisodes), ajout aux favoris | `lib/screens/character_detail_screen.dart` |
| Favoris               | Liste des personnages ajoutés en favoris, partagée avec les autres écrans            | `lib/screens/favorites_screen.dart`        |
| Lieux                 | Liste des lieux issue de l'API                                                       | `lib/screens/locations_screen.dart`        |
| Détail lieu           | Informations d'un lieu et liste de ses résidents, cliquables vers leur fiche         | `lib/screens/location_detail_screen.dart`  |

## API utilisée

- **Nom :** Rick and Morty API
- **Documentation :** https://rickandmortyapi.com/documentation
- **Clé nécessaire :** Non. L'API est publique et ne demande aucune authentification, donc aucun secret n'est présent dans le dépôt.

| Méthode | Endpoint                      | Utilisé dans                           |
| ------- | ----------------------------- | -------------------------------------- |
| GET     | `/character?page=1&name=rick` | `lib/services/rick_morty_service.dart` |
| GET     | `/character/{id}`             | `lib/services/rick_morty_service.dart` |
| GET     | `/location?page=1`            | `lib/services/rick_morty_service.dart` |
| GET     | `/location/{id}`              | `lib/services/rick_morty_service.dart` |

## Architecture

```
lib/
├── main.dart
├── models/      character.dart, location.dart, episode.dart
├── services/    rick_morty_service.dart, database_service.dart (SQLite)
├── providers/   favorites_provider.dart
├── screens/     home_screen.dart, characters_screen.dart, character_detail_screen.dart,
│                locations_screen.dart, location_detail_screen.dart, favorites_screen.dart
└── widgets/     character_card.dart, character_grid.dart
```

**État global :** `FavoritesProvider` (un `ChangeNotifier`) contient une `Map<int, Character>` des personnages mis en favoris, avec `isFavorite(id)`, `toggle(character)`, `favorites` et `count`. Il est fourni à la racine par `ChangeNotifierProvider` dans `main.dart`.

**Persistance (SQLite) :** les données sont gardées entre deux lancements dans une base SQLite locale (`rick_morty.db`), via les paquets `sqflite` (Android / iOS) et `sqflite_common_ffi_web` (navigateur, SQLite compilé en WebAssembly et stocké dans IndexedDB). Toutes les requêtes sont dans `lib/services/database_service.dart`.

| Table          | Contenu                                                                                     |
| -------------- | ------------------------------------------------------------------------------------------- |
| `favorites`    | Personnages favoris (JSON complet) et date d'ajout                                          |
| `game_guesses` | Essais de la partie du jour en cours, par jeu (`hints` / `blur`) ; vidée à chaque nouveau personnage du jour |
| `games`        | Archive : une ligne par jeu et par jour (personnage, statut, nombre d'essais), pour les statistiques |

Les options du jeu de l'image floutée (flou progressif, couleurs) sont de simples préférences : elles sont stockées avec `shared_preferences`, pas dans SQLite.

`FavoritesProvider.load()` lit les favoris au démarrage ; `toggle` met l'écran à jour immédiatement puis écrit en base. Les écrans de jeu rechargent la partie du jour à l'ouverture et enregistrent chaque essai.

Il est **lu** par `CharacterGrid` (cœur de chaque carte, utilisé par la liste, les favoris et les résidents d'un lieu), `CharacterDetailScreen` (cœur de l'AppBar), `FavoritesScreen` (liste des favoris) et `HomeScreen` (badge de la barre de navigation). Il est **modifié** via `toggle` depuis les cœurs de `CharacterGrid` et de `CharacterDetailScreen`.

## Respect des exigences

| N°  | Exigence                             | Où dans le code              | Remarque                               |
| --- | ------------------------------------ | ---------------------------- | -------------------------------------- |
| E1  | 4 à 5 écrans minimum                 | [fichiers]                   | [nombre d'écrans]                      |
| E2  | Liste issue d'un webservice          | [fichier et widget]          | [gestion du chargement et des erreurs] |
| E3  | Écran de détail pour chaque élément  | [fichier]                    | [ce qui est passé à l'écran]           |
| E4  | État global avec Provider            | [fichier]                    | [données partagées]                    |
| E5  | Layouts                              | [écrans les plus travaillés] | [adaptation aux tailles d'écran]       |
| E6  | Stateful widget qui modifie le rendu | [fichier et widget]          | [ce qui change à l'écran]              |
| E7  | Navigation                           | [fichiers]                   | [données transmises]                   |

## Installation et lancement

Prérequis : Flutter 3.50.1.

```bash
git clone https://github.com/yann97one/2627-ESGI-M2-IW-Flutter-Yannis.git
cd rick_and_morty_index
flutter pub get
flutter run
```

[Précisions éventuelles : appareil conseillé, clé d'API à fournir, compte de test...]

## Difficultés rencontrées

- [Difficulté et solution trouvée]
- [Difficulté et solution trouvée]

## Pistes d'amélioration

- [Ce que vous ajouteriez avec plus de temps]
