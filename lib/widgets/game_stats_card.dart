import 'package:material_ui/material_ui.dart';

import '../models/game_stats.dart';

/// Bilan du joueur, lu dans l'archive des parties (table `games`).
class GameStatsCard extends StatelessWidget {
  final GameStats stats;

  const GameStatsCard({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final average = stats.averageAttempts;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        // Wrap : les chiffres passent à la ligne sur petit écran.
        child: Wrap(
          alignment: WrapAlignment.spaceAround,
          spacing: 16,
          runSpacing: 8,
          children: [
            _Stat(label: 'Parties', value: '${stats.played}'),
            _Stat(label: 'Trouvés', value: '${stats.won}'),
            _Stat(
              label: 'Essais (moy.)',
              value: average == null ? '-' : average.toStringAsFixed(1),
            ),
            _Stat(
              label: 'Record',
              value: stats.bestAttempts == null ? '-' : '${stats.bestAttempts}',
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: theme.textTheme.titleLarge),
        Text(label, style: theme.textTheme.labelSmall),
      ],
    );
  }
}
