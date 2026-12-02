import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:rick_and_morty_index/widgets/fade_slide_in.dart';

import '../models/character.dart';
import '../providers/favorites_provider.dart';
import '../screens/character_detail_screen.dart';
import 'character_card.dart';

class CharacterGrid extends StatelessWidget {
  final List<Character> characters;
  final ScrollController? controller;
  final String heroPrefix;

  const CharacterGrid({
    super.key,
    required this.characters,
    this.controller,
    required this.heroPrefix,
  });

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();

    return GridView.builder(
      controller: controller,
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: characters.length,
      itemBuilder: (context, i) {
        final c = characters[i];
        final tag = '$heroPrefix-${c.id}';
        return FadeSlideIn(
          index: i,
          child: CharacterCard(
            character: c,
            heroTag: tag,
            isFavorite: favorites.isFavorite(c.id),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    CharacterDetailScreen(character: c, heroTag: tag),
              ),
            ),
            onFavoriteToggle: () => favorites.toggle(c),
          ),
        );
      },
    );
  }
}
