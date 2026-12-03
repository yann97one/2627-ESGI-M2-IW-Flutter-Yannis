import 'dart:convert';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:sqflite/sqflite.dart';

import '../models/card_pack.dart';
import '../models/character.dart';
import '../models/collected_card.dart';
import '../models/game_stats.dart';
import '../models/rarity.dart';

/// Accès à la base SQLite locale (un seul fichier : rick_morty.db).
///
/// Une seule instance pour toute l'app (`DatabaseService.instance`) :
/// la base est ouverte au premier accès, puis réutilisée.
class DatabaseService {
  DatabaseService._(this._path);
  static final DatabaseService instance = DatabaseService._('rick_morty.db');

  /// Base temporaire en mémoire, vidée à la fermeture (pour les tests).
  DatabaseService.inMemory() : _path = inMemoryDatabasePath;

  /// Base dans un fichier choisi (pour tester la mise à jour du schéma).
  @visibleForTesting
  DatabaseService.at(String path) : _path = path;

  static const _version = 3;

  final String _path;
  Future<Database>? _opening;

  /// On garde le Future (et pas la base) : si deux écrans demandent la base
  /// en même temps au démarrage, elle n'est quand même ouverte qu'une fois.
  Future<Database> get _database {
    // Chemin relatif : sqflite le place dans le dossier des bases de
    // l'appareil (Android / iOS) ou dans IndexedDB sur le web.
    return _opening ??= openDatabase(
      _path,
      version: _version,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> close() async {
    final db = await _opening;
    _opening = null;
    await db?.close();
  }

  /// Création des tables, appelée seulement à la toute première ouverture.
  Future<void> _onCreate(Database db, int version) async {
    // Personnage complet en JSON : l'écran Favoris s'affiche sans l'API.
    await db.execute('''
      CREATE TABLE favorites (
        id       INTEGER PRIMARY KEY,
        data     TEXT    NOT NULL,
        added_at INTEGER NOT NULL
      )
    ''');

    // Essais de la partie en cours : un essai = une ligne.
    // game : 'hints' ou 'blur', day : 'AAAA-MM-JJ'.
    // Vidée dès qu'un nouveau personnage du jour arrive.
    await db.execute('''
      CREATE TABLE game_guesses (
        game         TEXT    NOT NULL,
        day          TEXT    NOT NULL,
        position     INTEGER NOT NULL,
        character_id INTEGER NOT NULL,
        data         TEXT    NOT NULL,
        PRIMARY KEY (game, day, character_id)
      )
    ''');

    await _createGames(db);
    await _createCards(db);
  }

  /// Archive : une ligne par jeu et par jour, gardée pour les statistiques.
  Future<void> _createGames(Database db) async {
    await db.execute('''
      CREATE TABLE games (
        game        TEXT    NOT NULL,
        day         TEXT    NOT NULL,
        target_id   INTEGER NOT NULL,
        target_name TEXT    NOT NULL,
        status      TEXT    NOT NULL,
        attempts    INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (game, day)
      )
    ''');
  }

  /// Cartes à collectionner (v3). Chaque ligne porte le `player_id`
  /// du joueur (UUID local, voir PlayerService).
  Future<void> _createCards(Database db) async {
    // Collection : une ligne par carte, `count` = nombre d'exemplaires.
    await db.execute('''
      CREATE TABLE cards (
        player_id      TEXT    NOT NULL,
        character_id   INTEGER NOT NULL,
        data           TEXT    NOT NULL,
        rarity         TEXT    NOT NULL,
        count          INTEGER NOT NULL DEFAULT 1,
        first_obtained INTEGER NOT NULL,
        PRIMARY KEY (player_id, character_id)
      )
    ''');

    // Historique de tous les tirages.
    // source : 'daily' (carte du jour) ou le nom du pack acheté.
    await db.execute('''
      CREATE TABLE card_draws (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        player_id    TEXT    NOT NULL,
        character_id INTEGER NOT NULL,
        source       TEXT    NOT NULL,
        day          TEXT    NOT NULL,
        drawn_at     INTEGER NOT NULL
      )
    ''');

    // Historique des achats (simulés pour l'instant).
    await db.execute('''
      CREATE TABLE purchases (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        player_id   TEXT    NOT NULL,
        pack        TEXT    NOT NULL,
        price_cents INTEGER NOT NULL,
        bought_at   INTEGER NOT NULL
      )
    ''');
  }

  /// Passage d'une ancienne version de la base à la nouvelle,
  /// sans perdre les favoris.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // v1 -> v2 : réglages déplacés dans shared_preferences,
      // abandons remplacés par le statut de la table games.
      await db.execute('DROP TABLE IF EXISTS settings');
      await db.execute('DROP TABLE IF EXISTS game_gave_up');
      await db.delete('game_guesses');
      await _createGames(db);
    }
    if (oldVersion < 3) {
      // v2 -> v3 : ajout des cartes, rien n'est supprimé.
      await _createCards(db);
    }
  }

  static Character _decode(Object? data) =>
      Character.fromJson(jsonDecode(data as String) as Map<String, dynamic>);

  // ---------- Favoris ----------

  /// Favoris dans l'ordre où ils ont été ajoutés.
  Future<List<Character>> getFavorites() async {
    final db = await _database;
    final rows = await db.query('favorites', orderBy: 'added_at ASC');
    return rows.map((r) => _decode(r['data'])).toList();
  }

  Future<void> addFavorite(Character c) async {
    final db = await _database;
    await db.insert('favorites', {
      'id': c.id,
      'data': jsonEncode(c.toJson()),
      'added_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> removeFavorite(int id) async {
    final db = await _database;
    // Paramètre "?" : jamais de valeur collée dans la requête SQL.
    await db.delete('favorites', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Jeux ----------

  /// Ouvre la partie du jour et renvoie ses essais (du premier au dernier).
  ///
  /// Si un nouveau personnage du jour est arrivé, la partie précédente est
  /// archivée (non finie = `unfinished`) et ses essais sont supprimés.
  /// Tout se fait dans une transaction : soit tout passe, soit rien.
  Future<List<Character>> openGame(
    String game,
    String day,
    Character target,
  ) async {
    final db = await _database;
    return db.transaction((txn) async {
      await txn.update(
        'games',
        {'status': GameStatus.unfinished.name},
        where: 'game = ? AND day <> ? AND status = ?',
        whereArgs: [game, day, GameStatus.playing.name],
      );
      await txn.delete(
        'game_guesses',
        where: 'game = ? AND day <> ?',
        whereArgs: [game, day],
      );
      await txn.insert('games', {
        'game': game,
        'day': day,
        'target_id': target.id,
        'target_name': target.name,
        'status': GameStatus.playing.name,
      }, conflictAlgorithm: ConflictAlgorithm.ignore); // déjà créée : on garde

      final rows = await txn.query(
        'game_guesses',
        where: 'game = ? AND day = ?',
        whereArgs: [game, day],
        orderBy: 'position ASC',
      );
      return rows.map((r) => _decode(r['data'])).toList();
    });
  }

  /// Enregistre un essai et augmente le compteur d'essais de la partie.
  Future<void> addGuess(
    String game,
    String day,
    int position,
    Character c,
  ) async {
    final db = await _database;
    await db.transaction((txn) async {
      final added = await txn.insert('game_guesses', {
        'game': game,
        'day': day,
        'position': position,
        'character_id': c.id,
        'data': jsonEncode(c.toJson()),
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      if (added == 0) return; // personnage déjà proposé : rien à compter
      await txn.rawUpdate(
        'UPDATE games SET attempts = attempts + 1 WHERE game = ? AND day = ?',
        [game, day],
      );
    });
  }

  Future<GameStatus> getStatus(String game, String day) async {
    final db = await _database;
    final rows = await db.query(
      'games',
      columns: ['status'],
      where: 'game = ? AND day = ?',
      whereArgs: [game, day],
    );
    if (rows.isEmpty) return GameStatus.playing;
    return GameStatus.values.byName(rows.first['status'] as String);
  }

  /// Fin de partie : gagnée ou abandonnée.
  Future<void> finishGame(String game, String day, GameStatus status) async {
    final db = await _database;
    await db.update(
      'games',
      {'status': status.name},
      where: 'game = ? AND day = ?',
      whereArgs: [game, day],
    );
  }

  /// Statistiques du joueur pour un jeu (parties terminées seulement).
  Future<GameStats> getStats(String game) async {
    final db = await _database;
    final rows = await db.rawQuery(
      '''
      SELECT COUNT(*)                                       AS played,
             SUM(CASE WHEN status = ? THEN 1 ELSE 0 END)    AS won,
             AVG(CASE WHEN status = ? THEN attempts END)    AS average,
             MIN(CASE WHEN status = ? THEN attempts END)    AS best
      FROM games
      WHERE game = ? AND status <> ?
      ''',
      [
        GameStatus.won.name,
        GameStatus.won.name,
        GameStatus.won.name,
        game,
        GameStatus.playing.name,
      ],
    );
    final r = rows.first;
    return GameStats(
      played: r['played'] as int,
      won: (r['won'] as int?) ?? 0,
      averageAttempts: (r['average'] as num?)?.toDouble(),
      bestAttempts: r['best'] as int?,
    );
  }

  // ---------- Cartes ----------

  /// Source d'un tirage gratuit (une fois par jour).
  static const dailySource = 'daily';

  /// Ajoute des cartes tirées à la collection du joueur.
  /// Carte déjà possédée : on augmente seulement son nombre d'exemplaires.
  Future<void> addCards(
    String playerId,
    List<Character> characters,
    String source,
    String day,
  ) async {
    final db = await _database;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.transaction((txn) async {
      for (final c in characters) {
        await txn.insert('card_draws', {
          'player_id': playerId,
          'character_id': c.id,
          'source': source,
          'day': day,
          'drawn_at': now,
        });
        final updated = await txn.rawUpdate(
          'UPDATE cards SET count = count + 1 '
          'WHERE player_id = ? AND character_id = ?',
          [playerId, c.id],
        );
        if (updated == 0) {
          await txn.insert('cards', {
            'player_id': playerId,
            'character_id': c.id,
            'data': jsonEncode(c.toJson()),
            'rarity': Rarity.fromEpisodeCount(c.episodeCount).name,
            'first_obtained': now,
          });
        }
      }
    });
  }

  /// La carte gratuite du jour a-t-elle déjà été tirée ?
  Future<bool> hasDailyDraw(String playerId, String day) async {
    final db = await _database;
    final rows = await db.query(
      'card_draws',
      columns: ['id'],
      where: 'player_id = ? AND source = ? AND day = ?',
      whereArgs: [playerId, dailySource, day],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> recordPurchase(String playerId, CardPack pack) async {
    final db = await _database;
    await db.insert('purchases', {
      'player_id': playerId,
      'pack': pack.name,
      'price_cents': pack.priceCents,
      'bought_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// Nombre d'achats du joueur (pour les tests et un futur historique).
  Future<int> countPurchases(String playerId) async {
    final db = await _database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS n FROM purchases WHERE player_id = ?',
      [playerId],
    );
    return rows.first['n'] as int;
  }

  /// Collection du joueur : de la plus rare à la plus commune, puis par nom.
  Future<List<CollectedCard>> getCollection(String playerId) async {
    final db = await _database;
    final rows = await db.query(
      'cards',
      where: 'player_id = ?',
      whereArgs: [playerId],
    );
    final cards = rows
        .map(
          (r) => CollectedCard(
            character: _decode(r['data']),
            rarity: Rarity.values.byName(r['rarity'] as String),
            count: r['count'] as int,
            firstObtained: DateTime.fromMillisecondsSinceEpoch(
              r['first_obtained'] as int,
            ),
          ),
        )
        .toList();
    cards.sort((a, b) {
      final byRarity = b.rarity.index.compareTo(a.rarity.index);
      if (byRarity != 0) return byRarity;
      return a.character.name.compareTo(b.character.name);
    });
    return cards;
  }
}

/// Clé du jour ('AAAA-MM-JJ') : une partie par jeu et par jour.
String todayKey() {
  final now = DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${now.year}-${two(now.month)}-${two(now.day)}';
}
