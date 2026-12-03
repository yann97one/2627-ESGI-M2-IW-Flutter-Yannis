import 'dart:math';

import '../models/character.dart';
import 'rick_morty_service.dart';

/// Tirage de cartes au hasard parmi tous les personnages de l'API.
///
/// Chaque personnage a la même chance de sortir : la rareté vient donc
/// de la série elle-même (peu de personnages apparaissent dans
/// beaucoup d'épisodes, donc peu de cartes légendaires).
class CardDrawService {
  final RickMortyService _api;
  final Random _random;

  CardDrawService({RickMortyService? api, Random? random})
    : _api = api ?? RickMortyService(),
      _random = random ?? Random();

  /// Nombre total de personnages, demandé une seule fois à l'API.
  int? _total;

  /// Nombre total de personnages (donc de cartes différentes).
  Future<int> totalCards() async => _total ??= await _api.getCharacterCount();

  /// Tire [n] cartes. Une même carte peut sortir plusieurs fois.
  Future<List<Character>> draw(int n) async {
    final total = await totalCards();
    final ids = List.generate(n, (_) => _random.nextInt(total) + 1);

    // Un seul appel pour tout le pack. L'API ne renvoie chaque personnage
    // qu'une fois : la Map permet de remettre les doublons.
    final characters = await _api.getCharactersByIds(ids.toSet().toList());
    final byId = {for (final c in characters) c.id: c};
    return [
      for (final id in ids)
        if (byId[id] != null) byId[id]!,
    ];
  }
}
