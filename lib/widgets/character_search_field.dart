import 'dart:async';

import 'package:material_ui/material_ui.dart'; // même import que dans le reste du projet

import '../models/character.dart';
import '../services/rick_morty_service.dart';
import 'character_suggestion.dart';

/// Champ de saisie avec suggestions (petites cartes) juste en dessous.
/// Entrée valide la première suggestion, un tap valide celle touchée.
class CharacterSearchField extends StatefulWidget {
  final ValueChanged<Character> onSelected;
  final Set<int> excludedIds;

  const CharacterSearchField({
    super.key,
    required this.onSelected,
    this.excludedIds = const {},
  });

  @override
  State<CharacterSearchField> createState() => _CharacterSearchFieldState();
}

class _CharacterSearchFieldState extends State<CharacterSearchField> {
  final _service = RickMortyService();
  final _controller = TextEditingController();
  Timer? _debounce;
  List<Character> _suggestions = [];

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    final query = value.trim();
    if (query.isEmpty) {
      setState(() => _suggestions = []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () => _search(query));
  }

  Future<void> _search(String query) async {
    try {
      final result = await _service.getCharacters(name: query);
      // Ignore la réponse si l'utilisateur a continué à taper entre-temps.
      if (!mounted || _controller.text.trim() != query) return;
      setState(() {
        _suggestions = result
            .where((c) => !widget.excludedIds.contains(c.id))
            .take(5)
            .toList();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _suggestions = []);
    }
  }

  void _submit([Character? chosen]) {
    _debounce?.cancel();
    final guess = chosen ?? (_suggestions.isEmpty ? null : _suggestions.first);
    if (guess == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Aucun personnage trouvé.')));
      return;
    }
    widget.onSelected(guess);
    setState(() {
      _suggestions = [];
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          onChanged: _onChanged,
          onSubmitted: (_) => _submit(),
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            hintText: 'Devine le personnage',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
        ),
        for (final c in _suggestions)
          CharacterSuggestion(character: c, onTap: () => _submit(c)),
      ],
    );
  }
}
