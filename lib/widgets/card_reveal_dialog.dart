import 'package:material_ui/material_ui.dart';

import '../models/collected_card.dart';
import 'fade_slide_in.dart';
import 'playing_card.dart';

/// Affiche les cartes qui viennent d'être tirées, en cascade.
Future<void> showCardReveal(BuildContext context, List<DrawnCard> cards) {
  return showDialog<void>(
    context: context,
    builder: (context) => _CardRevealDialog(cards: cards),
  );
}

class _CardRevealDialog extends StatelessWidget {
  final List<DrawnCard> cards;

  const _CardRevealDialog({required this.cards});

  @override
  Widget build(BuildContext context) {
    final newCount = cards.where((c) => c.isNew).length;
    final single = cards.length == 1;

    return AlertDialog(
      title: Text(single ? 'Votre carte' : 'Vos ${cards.length} cartes'),
      content: SizedBox(
        width: single ? 220 : 640,
        height: single ? 300 : 460,
        child: Column(
          children: [
            Text(
              newCount == 0
                  ? 'Que des cartes déjà dans votre collection.'
                  : '$newCount nouvelle${newCount > 1 ? 's' : ''} carte'
                        '${newCount > 1 ? 's' : ''} !',
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 200,
                  childAspectRatio: 0.72,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: cards.length,
                itemBuilder: (context, i) {
                  final card = cards[i];
                  return FadeSlideIn(
                    index: i,
                    child: PlayingCard(
                      character: card.character,
                      rarity: card.rarity,
                      isNew: card.isNew,
                      heroTag: 'reveal-$i-${card.character.id}',
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Super !'),
        ),
      ],
    );
  }
}
