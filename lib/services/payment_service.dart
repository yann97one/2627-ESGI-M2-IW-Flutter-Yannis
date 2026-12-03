import '../models/card_pack.dart';

/// Paiement d'un pack de cartes.
///
/// L'app n'utilise qu'un paiement simulé ([FakePaymentService]).
/// Pour un vrai paiement, il suffit d'écrire une autre implémentation :
/// - mobile : package in_app_purchase (Google Play / App Store) ;
/// - web : Stripe Checkout, avec un petit serveur qui crée la session.
/// Le reste de l'app ne change pas.
abstract class PaymentService {
  /// Renvoie true si le paiement est accepté.
  Future<bool> pay(CardPack pack);
}

/// Paiement factice : attend un peu (comme un vrai paiement) puis accepte.
/// Aucun débit, aucune donnée bancaire demandée.
class FakePaymentService implements PaymentService {
  final Duration delay;

  const FakePaymentService({this.delay = const Duration(milliseconds: 1500)});

  @override
  Future<bool> pay(CardPack pack) async {
    await Future<void>.delayed(delay);
    return true;
  }
}
