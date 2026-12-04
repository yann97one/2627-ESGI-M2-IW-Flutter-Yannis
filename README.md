# Rick and Morty Index

> Application Flutter pour les fans de Rick and Morty : on y parcourt les personnages et les lieux de la série, on garde ses favoris, on joue chaque jour à deviner un personnage et on collectionne des cartes.

## Auteur

| Nom     | Prénom | Compte GitHub |
| ------- | ------ | ------------- |
| Sileber | Yannis | @yann97one    |

## Présentation

**Problème ou besoin :** L'univers de Rick and Morty compte plus de 800 personnages, plus d'une centaine de lieux et une cinquantaine d'épisodes. Difficile de s'y retrouver. L'application permet d'explorer ces données, de rechercher un personnage, de garder ses préférés sous la main, et donne une raison de revenir chaque jour avec deux jeux et un tirage de cartes.

**Utilisateurs visés :** Les fans de la série, du curieux qui découvre l'univers au passionné qui cherche une information précise (origine d'un personnage, résidents d'un lieu...), sur téléphone comme sur un écran plus large (tablette, navigateur).

**Fonctionnalités principales :**

- Parcourir la liste des personnages avec chargement au défilement, recherche par nom et filtre par statut (vivant, mort, inconnu)
- Consulter la fiche d'un personnage (image, espèce, genre, origine, position, nombre d'épisodes) et ouvrir les lieux associés
- Explorer les lieux et leurs résidents
- Gérer une liste de favoris, sauvegardée sur l'appareil
- Deux jeux quotidiens : deviner le personnage du jour à l'aide d'indices, ou à partir de son image floutée, avec statistiques du joueur
- Cartes à collectionner : une carte gratuite par jour, des packs de 5, 10 ou 20 cartes (paiement simulé), cinq niveaux de rareté
- Version web déployée sur GitHub Pages

## Captures d'écran

| Personnages                                         | Détail d'un personnage                                  | Lieux                                       |
| --------------------------------------------------- | ------------------------------------------------------- | ------------------------------------------- |
| ![Personnages](docs/captures/personnages.png)       | ![Détail d'un personnage](docs/captures/detail_personnage.png) | ![Lieux](docs/captures/lieux.png)    |

| Détail d'un lieu                                    | Jeu des indices                                         | Jeu de l'image floutée                      |
| --------------------------------------------------- | ------------------------------------------------------- | ------------------------------------------- |
| ![Détail d'un lieu](docs/captures/detail_lieu.png)  | ![Jeu des indices](docs/captures/jeu_indices.png)       | ![Image floutée](docs/captures/jeu_flou.png) |

| Cartes                                              | Ouverture d'un pack                                     | Favoris                                     |
| --------------------------------------------------- | ------------------------------------------------------- | ------------------------------------------- |
| ![Cartes](docs/captures/cartes.png)                 | ![Ouverture d'un pack](docs/captures/ouverture_pack.png) | ![Favoris](docs/captures/favoris.png)      |

## Écrans

La navigation principale se fait par une barre d'onglets en bas (ou un rail sur le côté sur grand écran) : Personnages, Lieux, Jeux, Cartes, Favoris.

| Écran                  | Rôle                                                                                         | Fichier                                    |
| ---------------------- | -------------------------------------------------------------------------------------------- | ------------------------------------------ |
| Accueil (navigation)   | Barre d'onglets ou rail selon la largeur, badge du nombre de favoris                         | `lib/screens/home_screen.dart`             |
| Personnages            | Grille des personnages, chargement au défilement, recherche par nom et filtre par statut     | `lib/screens/characters_screen.dart`       |
| Détail personnage      | Fiche complète d'un personnage, bouton favori, liens vers son origine et sa position         | `lib/screens/character_detail_screen.dart` |
| Lieux                  | Liste des lieux, chargement au défilement                                                    | `lib/screens/locations_screen.dart`        |
| Détail lieu            | Informations d'un lieu et grille de ses résidents, cliquables vers leur fiche                | `lib/screens/location_detail_screen.dart`  |
| Jeux                   | Deux onglets : jeu des indices et jeu de l'image floutée                                     | `lib/screens/games_screen.dart`            |
| Jeu des indices        | Deviner le personnage du jour ; chaque essai indique statut, espèce, genre, origine, position et nombre d'épisodes (plus / moins) | `lib/screens/game_screen.dart` |
| Jeu de l'image floutée | Deviner le personnage du jour à partir de son image floutée ; options flou progressif et couleurs | `lib/screens/blur_game_screen.dart`   |
| Cartes                 | Tirage gratuit du jour, boutique de packs et collection filtrable par rareté                  | `lib/screens/cards_screen.dart`            |
| Paiement               | Récapitulatif du pack et paiement simulé, renvoie les cartes tirées                          | `lib/screens/checkout_screen.dart`         |
| Favoris                | Grille des personnages mis en favoris                                                        | `lib/screens/favorites_screen.dart`        |

## API utilisée

- **Nom :** Rick and Morty API
- **Documentation :** https://rickandmortyapi.com/documentation
- **Clé nécessaire :** Non. L'API est publique et ne demande aucune authentification, donc aucun secret n'est présent dans le dépôt.

| Méthode | Endpoint                                     | Utilisé pour                                                   |
| ------- | -------------------------------------------- | -------------------------------------------------------------- |
| GET     | `/character?page=1&name=rick&status=alive`   | Liste des personnages, recherche, suggestions dans les jeux    |
| GET     | `/character`                                 | Nombre total de personnages (`info.count`) pour les tirages    |
| GET     | `/character/{id}`                            | Personnage du jour dans les jeux                               |
| GET     | `/character/{id1},{id2},...`                 | Résidents d'un lieu, cartes d'un pack (un seul appel)          |
| GET     | `/location?page=1`                           | Liste des lieux                                                |
| GET     | `/location/{id}`                             | Détail d'un lieu                                               |

Tous les appels sont dans `lib/services/rick_morty_service.dart`.

## Architecture

```
lib/
├── main.dart          initialisation (SQLite web, identifiant joueur), providers, thème
├── models/            character, character_place, location, episode, guess_hint, game_stats,
│                      rarity, card_pack, collected_card
├── services/          rick_morty_service (API), database_service (SQLite),
│                      card_draw_service (tirages), payment_service (paiement simulé),
│                      player_service (identifiant du joueur)
├── providers/         favorites_provider, cards_provider
├── screens/           un fichier par écran (voir le tableau ci-dessus)
├── theme/             app_theme (couleurs et thème de l'app)
└── widgets/           character_card, character_grid, playing_card, card_pack_stack,
                       card_reveal_dialog, guess_row, obscured_image, portal_loader...
test/
├── widget_test.dart
└── database_service_test.dart
```

### État global (Provider)

Deux `ChangeNotifier` sont fournis à la racine par un `MultiProvider` dans `main.dart` :

- **`FavoritesProvider`** : une `Map<int, Character>` des favoris, avec `isFavorite(id)`, `toggle(character)`, `favorites` et `count`. `load()` lit la base au démarrage ; `toggle` met l'écran à jour tout de suite puis écrit en base.
  - **Lu** par `CharacterGrid` (cœur de chaque carte, utilisé par la liste, les favoris et les résidents d'un lieu), `CharacterDetailScreen` (cœur de l'AppBar), `FavoritesScreen` et `HomeScreen` (badge de l'onglet Favoris).
  - **Modifié** par `toggle` depuis les cœurs de `CharacterGrid` et de `CharacterDetailScreen`.
- **`CardsProvider`** : la collection de cartes du joueur, le tirage du jour (`canDrawDaily`, `drawDaily()`), l'achat de packs (`buyPack()`) et un indicateur `busy` pendant un tirage ou un paiement.
  - **Lu** par `CardsScreen` (collection, bouton du tirage du jour).
  - **Modifié** par `drawDaily()` depuis `CardsScreen` et `buyPack()` depuis `CheckoutScreen`.

### Persistance (SQLite)

Les données sont gardées entre deux lancements dans une base SQLite locale (`rick_morty.db`), via `sqflite` (Android / iOS) et `sqflite_common_ffi_web` (navigateur : SQLite compilé en WebAssembly, données stockées dans IndexedDB). Toutes les requêtes sont dans `lib/services/database_service.dart`. La base est en version 3, avec une migration (`onUpgrade`) qui garde les données des versions précédentes.

| Table          | Contenu                                                                                                       |
| -------------- | ------------------------------------------------------------------------------------------------------------- |
| `favorites`    | Personnages favoris (JSON complet) et date d'ajout                                                            |
| `game_guesses` | Essais de la partie du jour en cours, par jeu (`hints` / `blur`) ; vidée à chaque nouveau personnage du jour |
| `games`        | Archive : une ligne par jeu et par jour (personnage, statut, nombre d'essais), pour les statistiques          |
| `cards`        | Collection : une ligne par joueur et par personnage, avec la rareté et le nombre d'exemplaires                |
| `card_draws`   | Historique des tirages (carte du jour ou pack), sert aussi à limiter le tirage gratuit à un par jour          |
| `purchases`    | Packs achetés, avec le prix en centimes                                                                       |

Les options du jeu de l'image floutée (flou progressif, couleurs) et l'identifiant du joueur (UUID créé au premier lancement) sont de simples préférences, stockées avec `shared_preferences`.

### Jeux et cartes

- **Personnage du jour sans serveur :** l'id du personnage est calculé à partir de la date, donc tout le monde a le même personnage pendant la journée. Les deux jeux utilisent une formule différente pour ne pas tomber sur le même.
- **Rareté des cartes :** elle dépend du nombre d'épisodes où apparaît le personnage (1 : commune, 2-4 : peu commune, 5-14 : rare, 15-39 : épique, 40 et plus : légendaire). Chaque personnage a la même chance de sortir, la rareté vient donc de la série elle-même.
- **Paiement :** `PaymentService` est une interface. L'app n'utilise que `FakePaymentService`, qui attend un peu puis accepte : aucune donnée bancaire n'est demandée. Pour un vrai paiement, il suffirait d'écrire une autre implémentation (`in_app_purchase` sur mobile, Stripe sur le web) sans toucher au reste.

## Respect des exigences

| N°  | Exigence                             | Où dans le code                                                                                                  | Remarque                                                                                                                                                         |
| --- | ------------------------------------ | ---------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| E1  | 4 à 5 écrans minimum                 | `lib/screens/`                                                                                                   | 11 écrans (voir le tableau « Écrans »)                                                                                                                           |
| E2  | Liste issue d'un webservice          | `characters_screen.dart` (`CharactersScreen` + `CharacterGrid`), `locations_screen.dart`                        | Loader animé (`PortalLoader`) au premier chargement, barre de progression pour les pages suivantes, message d'erreur avec bouton « Réessayer », message si aucun résultat |
| E3  | Écran de détail pour chaque élément  | `character_detail_screen.dart`, `location_detail_screen.dart`                                                    | Le personnage est passé en entier (objet `Character` + tag `Hero`) ; pour un lieu, seul l'id est passé et l'écran charge le lieu puis ses résidents             |
| E4  | État global avec Provider            | `providers/favorites_provider.dart`, `providers/cards_provider.dart`, `main.dart`                                | Favoris partagés entre la liste, le détail, l'écran Favoris et le badge ; collection de cartes partagée entre Cartes et Paiement                                 |
| E5  | Layouts                              | `home_screen.dart`, `character_detail_screen.dart`, `character_grid.dart`, jeux                                  | `LayoutBuilder` : barre du bas sous 700 px, `NavigationRail` au-delà ; détail en colonne ou image et infos côte à côte ; grilles à largeur de case max (`SliverGridDelegateWithMaxCrossAxisExtent`) ; contenu des jeux limité à 700 px de large |
| E6  | Stateful widget qui modifie le rendu | `CharactersScreen`, `BlurGameScreen`, `_CardRevealDialog` (`card_reveal_dialog.dart`)                             | Recherche et filtres qui rechargent la grille ; image de moins en moins floue à chaque essai et interrupteurs d'options ; cartes retournées une par une avec un minuteur |
| E7  | Navigation                           | `home_screen.dart` (onglets), `character_grid.dart`, `character_detail_screen.dart`, `locations_screen.dart`, `cards_screen.dart` | `Navigator.push` vers le détail (objet `Character`), vers un lieu (`locationId`), vers le paiement (`CardPack`) ; l'écran de paiement renvoie les cartes tirées avec `Navigator.pop` |

## Installation et lancement

Prérequis : Flutter 3.50.1.

```bash
git clone https://github.com/yann97one/2627-ESGI-M2-IW-Flutter-Yannis.git
cd 2627-ESGI-M2-IW-Flutter-Yannis
flutter pub get
flutter run
```

- Aucune clé d'API ni compte de test n'est nécessaire.
- L'app fonctionne sur Android, iOS et dans un navigateur (`flutter run -d chrome`). Une connexion internet est nécessaire pour charger les données de l'API ; les favoris, parties et cartes déjà enregistrés restent sur l'appareil.
- La version web est publiée automatiquement sur GitHub Pages à chaque push sur `main` (`.github/workflows/deploy.yml`). Un second workflow lance `flutter analyze` à chaque push.
- Tests : `flutter test` (sérialisation, favoris, parties du jour, statistiques, rareté, prix des packs, cartes, migration de la base).

## Difficultés rencontrées

- **SQLite sur le web :** `sqflite` ne fonctionne pas dans un navigateur. J'ai ajouté `sqflite_common_ffi_web`, qui fait tourner SQLite en WebAssembly (`web/sqlite3.wasm`) et stocke la base dans IndexedDB ; il suffit de changer la `databaseFactory` au démarrage dans `main.dart`.
- **Particularités de l'API :** une recherche sans résultat renvoie une erreur 404 au lieu d'une liste vide, et `/character/1,2,3` renvoie un objet seul quand il n'y a qu'un id. Le service gère ces deux cas. Pour les packs, l'API ne renvoie qu'une fois un personnage demandé en double : une `Map` permet de remettre les doublons dans le tirage.
- **Personnage du jour identique pour tous sans serveur :** résolu en calculant l'id du personnage à partir du nombre de jours écoulés depuis une date fixe.
- **Garder l'état en changeant d'onglet :** la recherche, le défilement ou une partie en cours étaient perdus. J'utilise un `IndexedStack` pour les onglets principaux et `AutomaticKeepAliveClientMixin` pour les deux jeux.
- **Image de fond absente sur certains écrans :** les écrans ouverts avec `Navigator.push` n'avaient pas le fond. Le fond est maintenant posé dans le `builder` du `MaterialApp`, sous le `Navigator`, donc derrière tous les écrans.
- **Faire évoluer la base sans perdre les données :** l'ajout des tables de cartes passe par une migration (`onUpgrade`), testée dans `database_service_test.dart`.

## Pistes d'amélioration

- Un vrai compte joueur (par exemple Firebase, connexion anonyme puis compte lié) pour retrouver ses favoris et ses cartes sur un autre appareil ; l'identifiant local est perdu si on désinstalle l'app ou vide les données du navigateur.
- Un vrai paiement (`in_app_purchase` sur mobile, Stripe Checkout sur le web) à la place du paiement simulé.
- Un écran pour les épisodes (le modèle `Episode` existe déjà).
- Un mode hors ligne : garder en cache les dernières pages de l'API.
- Des échanges de cartes entre joueurs et un classement des jeux du jour.
