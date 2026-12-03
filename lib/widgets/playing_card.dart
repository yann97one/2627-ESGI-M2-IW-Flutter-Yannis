import 'package:material_ui/material_ui.dart';

import '../models/character.dart';
import '../models/rarity.dart';
import '../screens/character_detail_screen.dart';
import 'portal_loader.dart';

/// Carte à jouer d'un personnage : la couleur du cadre indique la rareté.
class PlayingCard extends StatelessWidget {
  final Character character;
  final Rarity rarity;

  /// Nombre d'exemplaires possédés (badge « x3 » si plus d'un).
  final int count;

  /// Badge « Nouvelle ! » sur l'écran de révélation.
  final bool isNew;

  final String heroTag;

  const PlayingCard({
    super.key,
    required this.character,
    required this.rarity,
    required this.heroTag,
    this.count = 1,
    this.isNew = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = rarity.color;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 3),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.35), const Color(0xFF1B2733)],
        ),
        boxShadow: [
          // Les cartes rares brillent un peu plus.
          BoxShadow(
            color: color.withValues(alpha: 0.15 + 0.1 * rarity.index),
            blurRadius: 4.0 + 4 * rarity.index,
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  CharacterDetailScreen(character: character, heroTag: heroTag),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: heroTag,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            character.image,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, progress) =>
                                progress == null
                                ? child
                                : const Center(child: PortalLoader()),
                            errorBuilder: (context, error, stack) =>
                                const Center(
                                  child: Icon(Icons.broken_image, size: 40),
                                ),
                          ),
                        ),
                      ),
                      if (count > 1)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: _Badge(text: 'x$count', color: Colors.black87),
                        ),
                      if (isNew)
                        const Positioned(
                          top: 4,
                          left: 4,
                          child: _Badge(
                            text: 'Nouvelle !',
                            color: Color(0xFFD63D2E),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  character.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  rarity.label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;

  const _Badge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
