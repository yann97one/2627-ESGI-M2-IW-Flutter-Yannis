import 'package:material_ui/material_ui.dart';
import 'package:rick_and_morty_index/widgets/location_avatar.dart';
import 'package:rick_and_morty_index/widgets/portal_loader.dart';

import '../models/location.dart';
import '../services/rick_morty_service.dart';
import 'location_detail_screen.dart';

class LocationsScreen extends StatefulWidget {
  const LocationsScreen({super.key});

  @override
  State<LocationsScreen> createState() => _LocationsScreenState();
}

class _LocationsScreenState extends State<LocationsScreen> {
  final _service = RickMortyService();

  final List<Location> _locations = [];
  int _page = 1;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_locations.isEmpty) {
      setState(() {
        _loading = true;
        _error = null;
      });
    } else {
      setState(() => _loadingMore = true);
    }

    try {
      final result = await _service.getLocations(page: _page);
      if (!mounted) return;
      setState(() {
        _locations.addAll(result);
        _hasMore = result.length == 20;
        _page++;
        _loading = false;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Impossible de charger les lieux.';
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lieux')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: PortalLoader());

    if (_error != null && _locations.isEmpty) {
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

    return ListView.builder(
      itemCount: _locations.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, i) {
        if (i == _locations.length) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: _loadingMore
                  ? const PortalLoader()
                  : OutlinedButton(
                      onPressed: _load,
                      child: const Text('Charger plus'),
                    ),
            ),
          );
        }

        final l = _locations[i];
        return ListTile(
          leading: LocationAvatar(type: l.type),
          title: Text(l.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            '${l.type.isEmpty ? 'Type inconnu' : l.type} - ${l.dimension}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => LocationDetailScreen(locationId: l.id),
            ),
          ),
        );
      },
    );
  }
}
