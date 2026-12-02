import 'package:flutter/foundation.dart';

import '../models/character.dart';

class FavoritesProvider extends ChangeNotifier {
  // On stocke les personnages entiers (et pas seulement leurs ids)
  // pour pouvoir afficher l'écran Favoris sans rappeler l'API.
  final Map<int, Character> _favorites = {};

  List<Character> get favorites => List.unmodifiable(_favorites.values);

  int get count => _favorites.length;

  bool isFavorite(int id) => _favorites.containsKey(id);

  void toggle(Character character) {
    if (_favorites.containsKey(character.id)) {
      _favorites.remove(character.id);
    } else {
      _favorites[character.id] = character;
    }
    notifyListeners();
  }
}
