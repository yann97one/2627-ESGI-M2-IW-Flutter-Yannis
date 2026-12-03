/// Statut d'une partie, tel qu'il est enregistré dans la table `games`.
enum GameStatus {
  playing, // partie du jour en cours
  won, // personnage trouvé
  gaveUp, // le joueur a abandonné
  unfinished, // le jour est passé sans que la partie soit finie
}

/// Bilan des parties archivées d'un jeu, calculé par une requête SQL.
class GameStats {
  final int played; // parties terminées (gagnées, abandonnées ou non finies)
  final int won;
  final double? averageAttempts; // moyenne d'essais des parties gagnées
  final int? bestAttempts; // meilleur score (moins d'essais)

  const GameStats({
    required this.played,
    required this.won,
    this.averageAttempts,
    this.bestAttempts,
  });
}
