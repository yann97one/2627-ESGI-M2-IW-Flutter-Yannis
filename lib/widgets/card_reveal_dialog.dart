import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/collected_card.dart';
import 'card_pack_stack.dart';
import 'playing_card.dart';

/// Ouverture des cartes tirées : elles arrivent face cachée puis sont
/// retournées une par une, de la plus commune à la plus rare.
/// La dernière, la meilleure du lot, se fait un peu attendre.
Future<void> showCardReveal(BuildContext context, List<DrawnCard> cards) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => _CardRevealDialog(cards: _rarestLast(cards)),
  );
}

/// Trie de la plus commune à la plus rare. À rareté égale, on garde
/// l'ordre du tirage (List.sort de Dart ne le garantit pas seul).
List<DrawnCard> _rarestLast(List<DrawnCard> cards) {
  final indexed = cards.indexed.toList()
    ..sort((a, b) {
      final byRarity = a.$2.rarity.index.compareTo(b.$2.rarity.index);
      return byRarity != 0 ? byRarity : a.$1.compareTo(b.$1);
    });
  return [for (final (_, card) in indexed) card];
}

class _CardRevealDialog extends StatefulWidget {
  final List<DrawnCard> cards;

  const _CardRevealDialog({required this.cards});

  @override
  State<_CardRevealDialog> createState() => _CardRevealDialogState();
}

class _CardRevealDialogState extends State<_CardRevealDialog> {
  /// Nombre de cartes déjà retournées.
  int _revealed = 0;
  Timer? _timer;
  late final List<GlobalKey> _keys = [
    for (final _ in widget.cards) GlobalKey(),
  ];

  bool get _done => _revealed >= widget.cards.length;

  @override
  void initState() {
    super.initState();
    _scheduleNext(const Duration(milliseconds: 600));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _scheduleNext(Duration delay) {
    _timer = Timer(delay, () {
      if (!mounted || _done) return;
      _scrollTo(_revealed);
      setState(() => _revealed++);
      if (_done) return;
      // Suspense avant la dernière carte, la plus rare.
      final isLast = _revealed == widget.cards.length - 1;
      _scheduleNext(Duration(milliseconds: isLast ? 1200 : 450));
    });
  }

  /// Fait défiler jusqu'à la carte qui va être retournée.
  void _scrollTo(int index) {
    final context = _keys[index].currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 300),
      alignment: 0.5,
    );
  }

  void _revealAll() {
    _timer?.cancel();
    setState(() => _revealed = widget.cards.length);
  }

  @override
  Widget build(BuildContext context) {
    final cards = widget.cards;
    final newCount = cards.where((c) => c.isNew).length;
    final single = cards.length == 1;

    return AlertDialog(
      title: Text(single ? 'Votre carte' : 'Vos ${cards.length} cartes'),
      content: SizedBox(
        width: single ? 220 : 640,
        height: single ? 320 : 480,
        child: Column(
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                key: ValueKey(_done),
                !_done
                    ? 'Ouverture...'
                    : newCount == 0
                    ? 'Que des cartes déjà dans votre collection.'
                    : '$newCount nouvelle${newCount > 1 ? 's' : ''} carte'
                          '${newCount > 1 ? 's' : ''} !',
              ),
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
                  return _FlipCard(
                    key: _keys[i],
                    flipped: i < _revealed,
                    // La dernière carte (la plus rare) a droit à son effet.
                    highlight: i == cards.length - 1 && cards.length > 1,
                    front: PlayingCard(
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
        if (_done)
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Super !'),
          )
        else
          TextButton(
            onPressed: _revealAll,
            child: const Text('Tout retourner'),
          ),
      ],
    );
  }
}

/// Carte qui se retourne (rotation 3D) : dos visible puis face.
class _FlipCard extends StatelessWidget {
  final bool flipped;
  final bool highlight;
  final Widget front;

  const _FlipCard({
    super.key,
    required this.flipped,
    required this.front,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: flipped ? 1 : 0),
      duration: Duration(milliseconds: highlight ? 900 : 500),
      curve: Curves.easeInOut,
      builder: (context, t, _) {
        final angle = t * math.pi;
        final showFront = angle > math.pi / 2;
        // Petit grossissement pendant le retournement, plus fort pour
        // la dernière carte.
        final scale = 1 + math.sin(t * math.pi) * (highlight ? 0.15 : 0.06);
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0015) // perspective
            ..scaleByDouble(scale, scale, 1, 1)
            ..rotateY(showFront ? angle - math.pi : angle),
          child: showFront ? front : const CardBack(),
        );
      },
    );
  }
}
