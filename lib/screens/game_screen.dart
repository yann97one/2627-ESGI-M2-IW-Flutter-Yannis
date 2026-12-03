import 'package:material_ui/material_ui.dart';
import 'package:rick_and_morty_index/widgets/character_search_field.dart';
import 'package:rick_and_morty_index/widgets/portal_loader.dart';

import '../models/character.dart';
import '../models/game_stats.dart';
import '../models/guess_hint.dart';
import '../services/database_service.dart';
import '../services/rick_morty_service.dart';
import '../widgets/game_stats_card.dart';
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

  static const _game = 'hints'; // nom du jeu dans la base

  final _service = RickMortyService();
  final _db = DatabaseService.instance;
  final String _day = todayKey(); // la partie sauvegardée est celle du jour

  Character? _target; // le personnage "en mémoire" du jour
  bool _loading = true;
  String? _error;

  final List<Character> _guesses = []; // la plus récente en premier
  GameStats? _stats; // bilan affiché en fin de partie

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
      // Reprise de la partie du jour si l'app a été fermée entre-temps
      // (et archivage de la précédente si le personnage a changé).
      final saved = await _db.openGame(_game, _day, target);
      final stats = await _db.getStats(_game);
      if (!mounted) return;
      setState(() {
        _target = target;
        _guesses
          ..clear()
          ..addAll(saved.reversed); // la plus récente en premier
        _stats = stats;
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

  Future<void> _submit(Character guess) async {
    if (_won) return;
    final position = _guesses.length;
    // L'écran est mis à jour d'abord, la base ensuite.
    setState(() => _guesses.insert(0, guess));
    try {
      await _db.addGuess(_game, _day, position, guess);
      if (!_won) return;
      await _db.finishGame(_game, _day, GameStatus.won);
      final stats = await _db.getStats(_game);
      if (mounted) setState(() => _stats = stats);
    } catch (e) {
      debugPrint('Sauvegarde impossible : $e'); // la partie continue en mémoire
    }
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
              ),
            if (_won && _stats != null) GameStatsCard(stats: _stats!),
            if (!_won)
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
