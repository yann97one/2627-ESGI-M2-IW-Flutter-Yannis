// lib/services/rick_morty_service.dart

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/character.dart';
import '../models/location.dart';

class RickMortyService {
  static const _baseUrl = 'https://rickandmortyapi.com/api';

  /// Personnages paginés, avec recherche par nom et filtre de statut optionnels.
  /// Renvoie une liste vide si rien ne correspond (l'API répond 404 dans ce cas).
  Future<List<Character>> getCharacters({
    int page = 1,
    String? name,
    String? status,
  }) async {
    final uri = Uri.parse('$_baseUrl/character').replace(
      queryParameters: {
        'page': '$page',
        if (name != null && name.isNotEmpty) 'name': name,
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );

    final response = await http.get(uri);

    if (response.statusCode == 404) return [];
    if (response.statusCode != 200) {
      throw Exception('Erreur ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['results'] as List)
        .map((e) => Character.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Location> getLocation(int id) async {
    final response = await http.get(Uri.parse('$_baseUrl/location/$id'));
    if (response.statusCode != 200) {
      throw Exception('Erreur ${response.statusCode}');
    }
    return Location.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<List<Location>> getLocations({int page = 1}) async {
    final response = await http.get(Uri.parse('$_baseUrl/location?page=$page'));
    if (response.statusCode != 200) {
      throw Exception('Erreur ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['results'] as List)
        .map((e) => Location.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Plusieurs personnages en un seul appel (/character/1,2,3).
  Future<List<Character>> getCharactersByIds(List<int> ids) async {
    if (ids.isEmpty) return [];

    final response = await http.get(
      Uri.parse('$_baseUrl/character/${ids.join(',')}'),
    );
    if (response.statusCode != 200) {
      throw Exception('Erreur ${response.statusCode}');
    }

    final data = jsonDecode(response.body);
    // Un seul id : l'API renvoie un objet et non une liste.
    if (data is Map<String, dynamic>) return [Character.fromJson(data)];
    return (data as List)
        .map((e) => Character.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Character> getCharacter(int id) async {
    final response = await http.get(Uri.parse('$_baseUrl/character/$id'));
    if (response.statusCode != 200) {
      throw Exception('Erreur ${response.statusCode}');
    }
    return Character.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  /// Nombre total de personnages (champ info.count de l'API).
  Future<int> getCharacterCount() async {
    final response = await http.get(Uri.parse('$_baseUrl/character'));
    if (response.statusCode != 200) {
      throw Exception('Erreur ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['info'] as Map<String, dynamic>)['count'] as int;
  }
}
