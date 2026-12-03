import 'package:material_ui/material_ui.dart';
import 'package:rick_and_morty_index/widgets/character_search_field.dart';
import 'package:rick_and_morty_index/widgets/portal_loader.dart';

import '../models/character.dart';
import '../models/guess_hint.dart';
import '../services/rick_morty_service.dart';
import '../widgets/guess_row.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final _service = RickMortyService();

  Character? _target; // le personnage "en mémoire" du jour
  bool _loading = true;
  String? _error;

  final List<Character> _guesses = []; // la plus récente en premier

  bool get _won => _guesses.any((g) => g.id == _target?.id);

  @override
  void initState() {
    super.initState();
    _loadTarget();
  }

  /// Même personnage pour tout le monde, pendant toute la journée,
  /// sans serveur : l'id est calculé à partir de la date.
  int _dailyId(int count) {
    final now = DateTime.now();
    final days = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(2024)).inDays;
    return (days * 7919) % count + 1;
  }

  Future<void> _loadTarget() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final count = await _service.getCharacterCount();
      final target = await _service.getCharacter(_dailyId(count));
      if (!mounted) return;
      setState(() {
        _target = target;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Impossible de charger le jeu.';
        _loading = false;
      });
    }
  }

  void _submit(Character guess) {
    if (_won) return;
    setState(() => _guesses.insert(0, guess));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return _buildBody(context); // à la place du Scaffold
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) return const Center(child: PortalLoader());

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _loadTarget,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    final target = _target!;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: ListView(
          padding: const EdgeInsets.all(12),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            if (_won)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.emoji_events),
                  title: Text("Bravo ! C'était ${target.name}"),
                  subtitle: Text('Trouvé en ${_guesses.length} essai(s)'),
                ),
              )
            else
              CharacterSearchField(
                excludedIds: _guesses.map((g) => g.id).toSet(),
                onSelected: _submit,
              ),
            const SizedBox(height: 12),
            if (_guesses.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('Aucune tentative pour le moment.')),
              )
            else
              for (final g in _guesses)
                GuessRow(guess: g, hints: compareCharacters(g, target)),
          ],
        ),
      ),
    );
  }
}
