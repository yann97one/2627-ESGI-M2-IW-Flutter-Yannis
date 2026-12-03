import 'package:flutter/foundation.dart';

import '../models/card_pack.dart';
import '../models/character.dart';
import '../models/collected_card.dart';
import '../models/rarity.dart';
import '../services/card_draw_service.dart';
import '../services/database_service.dart';
import '../services/payment_service.dart';

/// Cartes à collectionner : tirage gratuit du jour, achat de packs
/// et collection du joueur.
class CardsProvider extends ChangeNotifier {
  /// Identifiant du joueur (UUID local, voir PlayerService).
  final String playerId;
  final DatabaseService _db;
  final CardDrawService _draws;
  final PaymentService _payment;

  CardsProvider({
    required this.playerId,
    DatabaseService? db,
    CardDrawService? draws,
    PaymentService? payment,
  }) : _db = db ?? DatabaseService.instance,
       _draws = draws ?? CardDrawService(),
       _payment = payment ?? const FakePaymentService();

  /// Sans SQLite ni réseau (pour les tests de widgets).
  CardsProvider.inMemory()
    : playerId = 'test',
      _db = _NoDatabase(),
      _draws = CardDrawService(),
      _payment = const FakePaymentService(delay: Duration.zero);

  List<CollectedCard> _collection = [];
  bool _drewToday = false;
  bool _busy = false;
  int? _totalCards;

  List<CollectedCard> get collection => List.unmodifiable(_collection);

  /// Le joueur peut-il encore tirer sa carte gratuite aujourd'hui ?
  bool get canDrawDaily => !_drewToday && !_busy;

  /// La carte gratuite du jour a déjà été tirée.
  bool get drewToday => _drewToday;

  /// Un tirage ou un paiement est en cours.
  bool get busy => _busy;

  /// Nombre de cartes différentes possédées.
  int get distinctCount => _collection.length;

  /// Nombre total de cartes différentes (null tant que l'API n'a pas répondu).
  int? get totalCards => _totalCards;

  /// Lecture de la collection au démarrage.
  Future<void> load() async {
    try {
      _collection = await _db.getCollection(playerId);
      _drewToday = await _db.hasDailyDraw(playerId, todayKey());
      notifyListeners();
    } catch (e) {
      debugPrint('Lecture des cartes impossible : $e');
    }
    try {
      _totalCards = await _draws.totalCards();
      notifyListeners();
    } catch (e) {
      debugPrint('Nombre de personnages indisponible : $e');
    }
  }

  /// Tire la carte gratuite du jour.
  /// Lève une exception si l'API ne répond pas (l'écran affiche l'erreur).
  Future<List<DrawnCard>> drawDaily() async {
    if (!canDrawDaily) return [];
    return _run(() async {
      final drawn = await _draws.draw(1);
      final result = await _save(drawn, DatabaseService.dailySource);
      _drewToday = true;
      return result;
    });
  }

  /// Paie puis tire les cartes du pack.
  /// Renvoie une liste vide si le paiement est refusé.
  Future<List<DrawnCard>> buyPack(CardPack pack) async {
    if (_busy) return [];
    return _run(() async {
      if (!await _payment.pay(pack)) return <DrawnCard>[];
      await _db.recordPurchase(playerId, pack);
      final drawn = await _draws.draw(pack.size);
      return _save(drawn, pack.name);
    });
  }

  /// Enregistre les cartes tirées et indique celles qui sont nouvelles.
  Future<List<DrawnCard>> _save(List<Character> drawn, String source) async {
    final owned = {for (final c in _collection) c.character.id};
    final result = <DrawnCard>[];
    for (final c in drawn) {
      // add() renvoie false si l'id était déjà là : doublon dans le pack.
      result.add(
        DrawnCard(
          character: c,
          rarity: Rarity.fromEpisodeCount(c.episodeCount),
          isNew: owned.add(c.id),
        ),
      );
    }
    await _db.addCards(playerId, drawn, source, todayKey());
    _collection = await _db.getCollection(playerId);
    return result;
  }

  /// Marque l'opération en cours pendant [action], même en cas d'erreur.
  Future<T> _run<T>(Future<T> Function() action) async {
    _busy = true;
    notifyListeners();
    try {
      return await action();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}

/// Remplaçant sans base, pour les tests de widgets.
class _NoDatabase implements DatabaseService {
  @override
  Future<List<CollectedCard>> getCollection(String playerId) async => [];

  @override
  Future<bool> hasDailyDraw(String playerId, String day) async => false;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}
