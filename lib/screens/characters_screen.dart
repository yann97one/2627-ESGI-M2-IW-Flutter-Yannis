import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rick_and_morty_index/widgets/portal_loader.dart';

import '../models/character.dart';
import '../services/rick_morty_service.dart';
import '../widgets/character_grid.dart';

class CharactersScreen extends StatefulWidget {
  const CharactersScreen({super.key});

  @override
  State<CharactersScreen> createState() => _CharactersScreenState();
}

class _CharactersScreenState extends State<CharactersScreen> {
  static const _statuses = ['alive', 'dead', 'unknown'];

  final _service = RickMortyService();
  final _scroll = ScrollController();

  final List<Character> _characters = [];
  int _page = 1;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  String? _error;
  String _query = '';
  String? _status;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 300) {
        _load();
      }
    });
    _load(reset: true);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  FaIconData _statusIcon(String status) {
    switch (status) {
      case 'alive':
        return FontAwesomeIcons.heartPulse;
      case 'dead':
        return FontAwesomeIcons.skullCrossbones;
      default:
        return FontAwesomeIcons.circleQuestion;
    }
  }

  Future<void> _load({bool reset = false}) async {
    if (reset) {
      setState(() {
        _page = 1;
        _hasMore = true;
        _characters.clear();
        _loading = true;
        _error = null;
      });
    } else {
      if (_loading || _loadingMore || !_hasMore) return;
      setState(() => _loadingMore = true);
    }

    try {
      final result = await _service.getCharacters(
        page: _page,
        name: _query,
        status: _status,
      );
      if (!mounted) return;
      setState(() {
        _characters.addAll(result);
        _hasMore = result.length == 20;
        _page++;
        _loading = false;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Impossible de charger les personnages.';
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  void _setStatus(String status, bool selected) {
    setState(() => _status = selected ? status : null);
    _load(reset: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Personnages')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Rechercher un personnage',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(11),
                  child: FaIcon(FontAwesomeIcons.magnifyingGlass),
                ),
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (value) {
                _query = value.trim();
                _load(reset: true);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Wrap(
              spacing: 8,
              children: [
                for (final s in _statuses)
                  FilterChip(
                    avatar: FaIcon(_statusIcon(s), size: 18),
                    label: Text(s),
                    selected: _status == s,
                    onSelected: (selected) => _setStatus(s, selected),
                  ),
              ],
            ),
          ),
          Expanded(child: _buildContent()),
          if (_loadingMore) const LinearProgressIndicator(),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_loading) return const Center(child: PortalLoader());

    if (_error != null && _characters.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => _load(reset: true),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (_characters.isEmpty) {
      return const Center(child: Text('Aucun personnage trouvé.'));
    }

    return CharacterGrid(
      characters: _characters,
      controller: _scroll,
      heroPrefix: 'characters',
    );
  }
}
