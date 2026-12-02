import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/character.dart';
import '../providers/favorites_provider.dart';
import '../screens/character_detail_screen.dart';
import 'character_card.dart';

class CharacterGrid extends StatelessWidget {
  final List<Character> characters;
  final ScrollController? controller;

  const CharacterGrid({super.key, required this.characters, this.controller});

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
        return CharacterCard(
          character: c,
          isFavorite: favorites.isFavorite(c.id),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CharacterDetailScreen(character: c),
            ),
          ),
          onFavoriteToggle: () => favorites.toggle(c),
        );
      },
    );
  }
}
