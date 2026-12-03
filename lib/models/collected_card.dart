import 'character.dart';
import 'rarity.dart';

/// Une carte de la collection du joueur.
/// Une même carte peut être obtenue plusieurs fois : [count] exemplaires.
class CollectedCard {
  final Character character;
  final Rarity rarity;
  final int count;
  final DateTime firstObtained;

  const CollectedCard({
    required this.character,
    required this.rarity,
    required this.count,
    required this.firstObtained,
  });
}

/// Une carte qui vient d'être tirée, pour l'écran de révélation.
class DrawnCard {
  final Character character;
  final Rarity rarity;

  /// Première fois que le joueur obtient cette carte.
  final bool isNew;

  const DrawnCard({
    required this.character,
    required this.rarity,
    required this.isNew,
  });
}
