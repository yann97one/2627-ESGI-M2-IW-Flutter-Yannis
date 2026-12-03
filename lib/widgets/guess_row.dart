import 'package:material_ui/material_ui.dart';
import 'package:rick_and_morty_index/widgets/fade_slide_in.dart';

import '../models/character.dart';
import '../models/guess_hint.dart';
import '../theme/app_theme.dart'; // RickMortyColors

/// Une tentative : le personnage proposé et ses 6 indices colorés.
class GuessRow extends StatelessWidget {
  final Character guess;
  final List<GuessHint> hints;

  const GuessRow({super.key, required this.guess, required this.hints});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    guess.image,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) =>
                        const SizedBox(width: 48, height: 48),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    guess.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Wrap : les indices passent à la ligne, aucun débordement.
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < hints.length; i++)
                  FadeSlideIn(
                    index: i,
                    child: _HintTile(hint: hints[i]),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HintTile extends StatelessWidget {
  final GuessHint hint;

  const _HintTile({required this.hint});

  @override
  Widget build(BuildContext context) {
    final color = hint.state == HintState.correct
        ? RickMortyColors.alive
        : RickMortyColors.dead;

    final icon = switch (hint.state) {
      HintState.correct => Icons.check,
      HintState.wrong => Icons.close,
      HintState.higher => Icons.arrow_upward,
      HintState.lower => Icons.arrow_downward,
    };

    return Container(
      width: 130,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.25),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(hint.label, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  hint.value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, size: 18, color: color),
            ],
          ),
        ],
      ),
    );
  }
}
