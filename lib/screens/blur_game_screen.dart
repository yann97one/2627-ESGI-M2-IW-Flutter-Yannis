import 'package:material_ui/material_ui.dart';
import 'package:rick_and_morty_index/widgets/portal_loader.dart';

import '../models/character.dart';
import '../services/rick_morty_service.dart';
import '../theme/app_theme.dart'; // RickMortyColors
import '../widgets/character_search_field.dart';
import '../widgets/obscured_image.dart';

class BlurGameScreen extends StatefulWidget {
  const BlurGameScreen({super.key});

  @override
  State<BlurGameScreen> createState() => _BlurGameScreenState();
}

class _BlurGameScreenState extends State<BlurGameScreen>
    with AutomaticKeepAliveClientMixin {
  static const _maxSigma = 24.0;
  static const _step = 3.0; // flou perdu à chaque essai raté

  final _service = RickMortyService();

  Character? _target;
  bool _loading = true;
  String? _error;

  final List<Character> _guesses = [];
  bool _gaveUp = false;

  // Options activables par le joueur.
  bool _progressive = true; // l'image devient plus nette à chaque essai
  bool _showColor = false; // noir et blanc par défaut

  @override
  bool get wantKeepAlive => true; // garde la partie en changeant d'onglet

  bool get _won => _guesses.any((g) => g.id == _target?.id);
  bool get _revealed => _won || _gaveUp;

  double get _sigma {
    if (_revealed) return 0;
    if (!_progressive) return _maxSigma;
    final s = _maxSigma - _step * _guesses.length;
    return s < 0 ? 0 : s;
  }

  @override
  void initState() {
    super.initState();
    _loadTarget();
  }

  /// Personnage du jour, différent de celui du jeu d'indices
  /// (autre multiplicateur et décalage).
  int _dailyId(int count) {
    final now = DateTime.now();
    final days = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(2024)).inDays;
    return (days * 104729 + 331) % count + 1;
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

  @override
  Widget build(BuildContext context) {
    super.build(context); // requis par AutomaticKeepAliveClientMixin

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
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: ObscuredImage(
                  url: target.image,
                  sigma: _sigma,
                  grayscale: !_showColor && !_revealed,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text('Image de plus en plus nette'),
              subtitle: const Text('Un peu moins de flou à chaque essai raté'),
              value: _progressive,
              onChanged: (v) => setState(() => _progressive = v),
            ),
            SwitchListTile(
              title: const Text('Afficher les couleurs'),
              value: _showColor,
              onChanged: (v) => setState(() => _showColor = v),
            ),
            const SizedBox(height: 8),
            if (_revealed)
              Card(
                child: ListTile(
                  leading: Icon(_won ? Icons.emoji_events : Icons.flag),
                  title: Text(
                    _won
                        ? "Bravo ! C'était ${target.name}"
                        : "C'était ${target.name}",
                  ),
                  subtitle: _won
                      ? Text('Trouvé en ${_guesses.length} essai(s)')
                      : null,
                ),
              )
            else ...[
              CharacterSearchField(
                excludedIds: _guesses.map((g) => g.id).toSet(),
                onSelected: (c) => setState(() => _guesses.add(c)),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => setState(() => _gaveUp = true),
                  child: const Text('Abandonner'),
                ),
              ),
            ],
            if (_guesses.isNotEmpty && !_won) ...[
              const SizedBox(height: 8),
              Text('Essais ratés : ${_guesses.length}'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final g in _guesses)
                    Chip(
                      avatar: const Icon(
                        Icons.close,
                        size: 18,
                        color: RickMortyColors.dead,
                      ),
                      label: Text(g.name),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
