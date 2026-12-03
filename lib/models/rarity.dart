import 'package:material_ui/material_ui.dart';

/// Rareté d'une carte, calculée d'après le nombre d'épisodes du personnage :
/// plus il apparaît souvent dans la série, plus sa carte est rare.
///
/// L'ordre des valeurs va de la plus commune à la plus rare.
enum Rarity {
  common('Commune', Color(0xFF9E9E9E)),
  uncommon('Peu commune', Color(0xFF55CC44)),
  rare('Rare', Color(0xFF8ED1E8)),
  epic('Épique', Color(0xFFB36BFF)),
  legendary('Légendaire', Color(0xFFF4C430));

  final String label;
  final Color color;

  const Rarity(this.label, this.color);

  /// 1 épisode : commune ; 2-4 : peu commune ; 5-14 : rare ;
  /// 15-39 : épique ; 40 et plus : légendaire (Rick, Morty, les Smith).
  static Rarity fromEpisodeCount(int episodes) {
    if (episodes >= 40) return legendary;
    if (episodes >= 15) return epic;
    if (episodes >= 5) return rare;
    if (episodes >= 2) return uncommon;
    return common;
  }
}
