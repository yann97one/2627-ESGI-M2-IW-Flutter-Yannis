import 'package:flutter/foundation.dart';

import '../models/character.dart';
import '../services/database_service.dart';

class FavoritesProvider extends ChangeNotifier {
  final DatabaseService _db;

  FavoritesProvider() : _db = DatabaseService.instance;

  /// Favoris en mémoire seulement, sans SQLite (pour les tests).
  FavoritesProvider.inMemory() : _db = _NoDatabase();

  // On stocke les personnages entiers (et pas seulement leurs ids)
  // pour pouvoir afficher l'écran Favoris sans rappeler l'API.
  // La Map sert de copie en mémoire de la table `favorites`.
  final Map<int, Character> _favorites = {};

  List<Character> get favorites => List.unmodifiable(_favorites.values);

  int get count => _favorites.length;

  bool isFavorite(int id) => _favorites.containsKey(id);

  /// Lecture de la base au démarrage de l'app.
  Future<void> load() async {
    try {
      final saved = await _db.getFavorites();
      _favorites
        ..clear()
        ..addEntries(saved.map((c) => MapEntry(c.id, c)));
      notifyListeners();
    } catch (e) {
      debugPrint('Lecture des favoris impossible : $e');
    }
  }

  /// L'écran est mis à jour tout de suite, puis la base en arrière-plan.
  void toggle(Character character) {
    final Future<void> write;
    if (_favorites.containsKey(character.id)) {
      _favorites.remove(character.id);
      write = _db.removeFavorite(character.id);
    } else {
      _favorites[character.id] = character;
      write = _db.addFavorite(character);
    }
    notifyListeners();
    write.catchError(
      (Object e) => debugPrint('Écriture du favori impossible : $e'),
    );
  }
}

/// Remplaçant sans base, pour les tests de widgets.
class _NoDatabase implements DatabaseService {
  @override
  Future<List<Character>> getFavorites() async => [];

  @override
  Future<void> addFavorite(Character c) async {}

  @override
  Future<void> removeFavorite(int id) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}
