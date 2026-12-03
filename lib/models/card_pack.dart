/// Packs de cartes en vente. Le prix est en centimes
/// (jamais de double pour de l'argent : pas d'erreurs d'arrondi).
enum CardPack {
  small(5, 499),
  medium(10, 999),
  large(20, 1999);

  final int size;
  final int priceCents;

  const CardPack(this.size, this.priceCents);

  /// Prix affiché, au format français : « 4,99 € ».
  String get priceLabel => _euros(priceCents);

  /// Prix d'une carte du pack, arrondi au centime.
  String get unitPriceLabel => _euros((priceCents / size).round());

  static String _euros(int cents) {
    final decimals = (cents % 100).toString().padLeft(2, '0');
    return '${cents ~/ 100},$decimals €';
  }

  String get label => 'Pack de $size cartes';
}
