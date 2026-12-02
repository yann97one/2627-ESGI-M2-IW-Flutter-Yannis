// lib/screens/character_detail_screen.dart

import 'package:material_ui/material_ui.dart'; // même import que dans le reste du projet
import 'package:provider/provider.dart';
import 'package:rick_and_morty_index/models/character_place.dart';
import 'package:rick_and_morty_index/providers/favorites_provider.dart';
import 'package:rick_and_morty_index/screens/location_detail_screen.dart';

import '../models/character.dart';
import '../theme/app_theme.dart'; // pour RickMortyColors

class CharacterDetailScreen extends StatelessWidget {
  final Character character;
  final String heroTag;

  const CharacterDetailScreen({
    super.key,
    required this.character,
    required this.heroTag,
  });

  Color get _statusColor {
    switch (character.status) {
      case 'Alive':
        return RickMortyColors.alive;
      case 'Dead':
        return RickMortyColors.dead;
      default:
        return Colors.grey;
    }
  }

  void _openLocation(BuildContext context, CharacterPlace place) {
    final id = place.id;
    if (id == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LocationDetailScreen(locationId: id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final isFavorite = favorites.isFavorite(character.id);

    final image = Hero(
      tag: heroTag,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(
          aspectRatio: 1,
          child: Image.network(
            character.image,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) =>
                const Center(child: Icon(Icons.broken_image, size: 48)),
          ),
        ),
      ),
    );

    final infos = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(character.name, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: _statusColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(character.status),
          ],
        ),
        const SizedBox(height: 16),
        _InfoTile(
          icon: Icons.category,
          label: 'Espèce',
          value: character.species,
        ),
        if (character.type.isNotEmpty)
          _InfoTile(icon: Icons.science, label: 'Type', value: character.type),
        _InfoTile(icon: Icons.person, label: 'Genre', value: character.gender),
        _InfoTile(
          icon: Icons.public,
          label: 'Origine',
          value: character.origin.name,
          onTap: character.origin.id == null
              ? null
              : () => _openLocation(context, character.origin),
        ),
        _InfoTile(
          icon: Icons.place,
          label: 'Dernière position connue',
          value: character.location.name,
          onTap: character.location.id == null
              ? null
              : () => _openLocation(context, character.location),
        ),
        _InfoTile(
          icon: Icons.tv,
          label: 'Épisodes',
          value: '${character.episodeCount}',
        ),
      ],
    );

    return Scaffold(
      backgroundColor: RickMortyColors.space,
      appBar: AppBar(
        title: Text(character.name),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
            onPressed: () => favorites.toggle(character),
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Theme.of(context).colorScheme.tertiary : null,
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 700;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 320, child: image),
                      const SizedBox(width: 24),
                      Expanded(child: infos),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 400),
                          child: image,
                        ),
                      ),
                      const SizedBox(height: 16),
                      infos,
                    ],
                  ),
          );
        },
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label, style: Theme.of(context).textTheme.bodySmall),
      subtitle: Text(value, style: Theme.of(context).textTheme.bodyLarge),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
