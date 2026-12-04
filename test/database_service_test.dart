import 'package:flutter_test/flutter_test.dart';

import 'dart:io';

import 'package:rick_and_morty_index/models/card_pack.dart';
import 'package:rick_and_morty_index/models/character.dart';
import 'package:rick_and_morty_index/models/game_stats.dart';
import 'package:rick_and_morty_index/models/rarity.dart';
import 'package:rick_and_morty_index/services/database_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Character _character(int id, String name, {int episodes = 1}) =>
    Character.fromJson({
      'id': id,
      'name': name,
      'status': 'Alive',
      'species': 'Human',
      'type': '',
      'gender': 'Male',
      'origin': {'name': 'Earth (C-137)', 'url': ''},
      'location': {
        'name': 'Citadel of Ricks',
        'url': 'https://rickandmortyapi.com/api/location/3',
      },
      'image': 'https://rickandmortyapi.com/api/character/avatar/$id.jpeg',
      'episode': [
        for (var i = 1; i <= episodes; i++)
          'https://rickandmortyapi.com/api/episode/$i',
      ],
      'url': 'https://rickandmortyapi.com/api/character/$id',
      'created': '2017-11-04T18:48:46.250Z',
    });

void main() {
  // Dans les tests (sur l'ordinateur), SQLite passe par FFI.
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late DatabaseService db;

  setUp(() => db = DatabaseService.inMemory());
  tearDown(() => db.close());

  test('toJson puis fromJson redonne le même personnage', () {
    final rick = _character(1, 'Rick Sanchez');
    final copy = Character.fromJson(rick.toJson());

    expect(copy.name, rick.name);
    expect(copy.location.id, 3);
    expect(copy.episodeCount, 1);
    expect(copy.created, rick.created);
  });

  test('favoris : ajout, ordre, suppression', () async {
    await db.addFavorite(_character(1, 'Rick Sanchez'));
    await db.addFavorite(_character(2, 'Morty Smith'));
    await db.addFavorite(_character(1, 'Rick Sanchez')); // pas de doublon

    var favorites = await db.getFavorites();
    expect(favorites.map((c) => c.name), ['Morty Smith', 'Rick Sanchez']);

    await db.removeFavorite(2);
    favorites = await db.getFavorites();
    expect(favorites.map((c) => c.id), [1]);
  });

  test('jeux : essais de la partie du jour, sans doublon', () async {
    final target = _character(9, 'Mr. Poopybutthole');
    expect(await db.openGame('hints', '2026-12-03', target), isEmpty);

    await db.addGuess('hints', '2026-12-03', 0, _character(1, 'Rick'));
    await db.addGuess('hints', '2026-12-03', 1, _character(2, 'Morty'));
    await db.addGuess('hints', '2026-12-03', 2, _character(1, 'Rick'));
    await db.openGame('blur', '2026-12-03', target); // autre jeu : séparé

    // Réouverture le même jour : la partie est reprise.
    final saved = await db.openGame('hints', '2026-12-03', target);
    expect(saved.map((c) => c.name), ['Rick', 'Morty']);
    expect(await db.openGame('blur', '2026-12-03', target), isEmpty);
  });

  test('nouveau personnage du jour : essais vidés, partie archivée', () async {
    await db.openGame('hints', '2026-12-02', _character(9, 'Squanchy'));
    await db.addGuess('hints', '2026-12-02', 0, _character(1, 'Rick'));

    final saved = await db.openGame(
      'hints',
      '2026-12-03',
      _character(8, 'Bird'),
    );
    expect(saved, isEmpty);
    expect(await db.getStatus('hints', '2026-12-02'), GameStatus.unfinished);
    expect(await db.getStatus('hints', '2026-12-03'), GameStatus.playing);

    final stats = await db.getStats('hints');
    expect(stats.played, 1); // la partie du jour n'est pas encore comptée
    expect(stats.won, 0);
  });

  test('statistiques : parties gagnées, moyenne et record', () async {
    Future<void> play(String day, int attempts, GameStatus end) async {
      await db.openGame('blur', day, _character(100, 'Cible'));
      for (var i = 0; i < attempts; i++) {
        await db.addGuess('blur', day, i, _character(i + 1, 'Essai $i'));
      }
      await db.finishGame('blur', day, end);
    }

    await play('2026-12-01', 4, GameStatus.won);
    await play('2026-12-02', 2, GameStatus.won);
    await play('2026-12-03', 5, GameStatus.gaveUp);

    final stats = await db.getStats('blur');
    expect(stats.played, 3);
    expect(stats.won, 2);
    expect(stats.averageAttempts, 3);
    expect(stats.bestAttempts, 2);
  });

  test('rareté selon le nombre d\'épisodes', () {
    expect(Rarity.fromEpisodeCount(1), Rarity.common);
    expect(Rarity.fromEpisodeCount(2), Rarity.uncommon);
    expect(Rarity.fromEpisodeCount(4), Rarity.uncommon);
    expect(Rarity.fromEpisodeCount(5), Rarity.rare);
    expect(Rarity.fromEpisodeCount(15), Rarity.epic);
    expect(Rarity.fromEpisodeCount(39), Rarity.epic);
    expect(Rarity.fromEpisodeCount(40), Rarity.legendary);
  });

  test('prix des packs', () {
    expect(CardPack.small.priceLabel, '4,99 €');
    expect(CardPack.large.priceLabel, '19,99 €');
    expect(CardPack.medium.unitPriceLabel, '1,00 €');
  });

  test('cartes : doublons comptés, rareté, tri', () async {
    final rick = _character(1, 'Rick Sanchez', episodes: 51);
    final bird = _character(47, 'Birdperson', episodes: 6);
    await db.addCards('p1', [bird, rick], 'small', '2026-12-03');
    await db.addCards('p1', [rick], 'daily', '2026-12-03');

    final cards = await db.getCollection('p1');
    expect(cards.map((c) => c.character.name), ['Rick Sanchez', 'Birdperson']);
    expect(cards.first.count, 2);
    expect(cards.first.rarity, Rarity.legendary);
    expect(cards.last.rarity, Rarity.rare);
  });

  test('cartes : chaque joueur a sa collection', () async {
    await db.addCards('p1', [_character(1, 'Rick')], 'daily', '2026-12-03');
    expect(await db.getCollection('p1'), hasLength(1));
    expect(await db.getCollection('p2'), isEmpty);
  });

  test('carte du jour : une seule par jour', () async {
    expect(await db.hasDailyDraw('p1', '2026-12-03'), isFalse);
    await db.addCards('p1', [_character(1, 'Rick')], 'daily', '2026-12-03');
    expect(await db.hasDailyDraw('p1', '2026-12-03'), isTrue);
    expect(await db.hasDailyDraw('p1', '2026-12-04'), isFalse);
    expect(await db.hasDailyDraw('p2', '2026-12-03'), isFalse);

    // Un pack acheté ne compte pas comme tirage du jour.
    await db.addCards('p3', [_character(1, 'Rick')], 'small', '2026-12-03');
    expect(await db.hasDailyDraw('p3', '2026-12-03'), isFalse);
  });

  test('achats enregistrés', () async {
    await db.recordPurchase('p1', CardPack.small);
    await db.recordPurchase('p1', CardPack.large);
    expect(await db.countPurchases('p1'), 2);
    expect(await db.countPurchases('p2'), 0);
  });

  test('mise à jour v2 -> v3 : favoris gardés, tables cartes créées', () async {
    final dir = await Directory.systemTemp.createTemp('rm_db');
    final path = '${dir.path}/v2.db';

    // Base v2 avec un favori, comme sur un appareil déjà installé.
    final old = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (d, _) async {
          await d.execute(
            'CREATE TABLE favorites (id INTEGER PRIMARY KEY, '
            'data TEXT NOT NULL, added_at INTEGER NOT NULL)',
          );
          await d.execute(
            'CREATE TABLE game_guesses (game TEXT, day TEXT, position INTEGER, '
            'character_id INTEGER, data TEXT, '
            'PRIMARY KEY (game, day, character_id))',
          );
          await d.execute(
            'CREATE TABLE games (game TEXT, day TEXT, target_id INTEGER, '
            'target_name TEXT, status TEXT, attempts INTEGER DEFAULT 0, '
            'PRIMARY KEY (game, day))',
          );
        },
      ),
    );
    await old.close();
    final v2 = DatabaseService.at(path);
    // Écrit avec le schéma v2 via sqflite directement.
    final raw = await databaseFactory.openDatabase(path);
    await raw.insert('favorites', {'id': 1, 'data': '{}', 'added_at': 0});
    await raw.close();

    // Ouverture par l'app (v3) : migration.
    await v2.addCards('p1', [_character(2, 'Morty')], 'daily', '2026-12-03');
    expect(await v2.getCollection('p1'), hasLength(1));
    final check = await databaseFactory.openDatabase(path);
    final favs = await check.query('favorites');
    expect(favs, hasLength(1));
    expect(await check.getVersion(), 3);
    await check.close();
    await v2.close();
    await dir.delete(recursive: true);
  });
}
