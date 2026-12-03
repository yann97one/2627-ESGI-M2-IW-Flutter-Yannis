import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// Identifiant du joueur, sans authentification.
///
/// Un UUID est créé au premier lancement puis gardé dans shared_preferences.
/// Toutes les cartes, tirages et achats en base portent cet identifiant :
/// le jour où l'app aura un serveur (ou Firebase, connexion anonyme puis
/// compte lié), les données seront déjà rattachées à un joueur.
///
/// Limites : l'identifiant est perdu si on vide les données du navigateur
/// ou si on désinstalle l'app, et il ne suit pas le joueur sur un autre
/// appareil. Seul un vrai compte règle ces deux points.
class PlayerService {
  static const _key = 'player_id';

  /// Lit l'identifiant du joueur, ou le crée s'il n'existe pas encore.
  static Future<String> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved != null) return saved;

    final id = const Uuid().v4();
    await prefs.setString(_key, id);
    return id;
  }
}
