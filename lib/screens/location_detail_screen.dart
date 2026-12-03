// lib/screens/location_detail_screen.dart

import 'package:material_ui/material_ui.dart'; // même import que dans le reste du projet
import 'package:provider/provider.dart';
import 'package:rick_and_morty_index/services/rick_morty_service.dart';
import 'package:rick_and_morty_index/widgets/location_avatar.dart';
import 'package:rick_and_morty_index/widgets/portal_loader.dart';

import '../models/character.dart';
import '../models/location.dart';
import '../providers/favorites_provider.dart';
import '../widgets/character_card.dart';
import 'character_detail_screen.dart';

class LocationDetailScreen extends StatefulWidget {
  final int locationId;

  const LocationDetailScreen({super.key, required this.locationId});

  @override
  State<LocationDetailScreen> createState() => _LocationDetailScreenState();
}

class _LocationDetailScreenState extends State<LocationDetailScreen> {
  final _service = RickMortyService();

  bool _loading = true;
  String? _error;
  Location? _location;
  List<Character> _residents = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final location = await _service.getLocation(widget.locationId);
      final residents = await _service.getCharactersByIds(location.residentIds);
      if (!mounted) return;
      setState(() {
        _location = location;
        _residents = residents;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Impossible de charger le lieu.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_location?.name ?? 'Lieu')),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) {
      return const Center(child: PortalLoader());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            const SizedBox(height: 12),
            FilledButton(onPressed: _load, child: const Text('Réessayer')),
          ],
        ),
      );
    }

    final location = _location!;
    final favorites = context.watch<FavoritesProvider>();
    final theme = Theme.of(context);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LocationAvatar(type: location.type, size: 72),
                Text(location.name, style: theme.textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text(
                  'Type : ${location.type.isEmpty ? 'inconnu' : location.type}',
                ),
                Text('Dimension : ${location.dimension}'),
                const SizedBox(height: 16),
                Text(
                  'Résidents (${location.residentCount})',
                  style: theme.textTheme.titleLarge,
                ),
              ],
            ),
          ),
        ),
        if (_residents.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Aucun résident connu.'),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.all(12),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                childAspectRatio: 0.75,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _residents.length,
              itemBuilder: (context, i) {
                final c = _residents[i];
                final tag = 'residents-${c.id}';
                return CharacterCard(
                  heroTag: tag,
                  character: c,
                  isFavorite: favorites.isFavorite(c.id),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          CharacterDetailScreen(character: c, heroTag: tag),
                    ),
                  ),
                  onFavoriteToggle: () => favorites.toggle(c),
                );
              },
            ),
          ),
      ],
    );
  }
}
