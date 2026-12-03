import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/card_pack.dart';
import '../models/collected_card.dart';
import '../models/rarity.dart';
import '../providers/cards_provider.dart';
import '../widgets/card_pack_stack.dart';
import '../widgets/card_reveal_dialog.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/playing_card.dart';
import 'checkout_screen.dart';

/// Onglet Cartes : tirage gratuit du jour, boutique de packs, collection.
class CardsScreen extends StatefulWidget {
  const CardsScreen({super.key});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  /// Filtre de la collection (null = toutes les raretés).
  Rarity? _filter;

  Future<void> _drawDaily() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final cards = await context.read<CardsProvider>().drawDaily();
      if (!mounted || cards.isEmpty) return;
      await showCardReveal(context, cards);
    } catch (e) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Tirage impossible, vérifiez votre connexion.'),
        ),
      );
    }
  }

  Future<void> _buy(CardPack pack) async {
    final cards = await Navigator.push<List<DrawnCard>>(
      context,
      MaterialPageRoute(builder: (_) => CheckoutScreen(pack: pack)),
    );
    if (!mounted || cards == null || cards.isEmpty) return;
    await showCardReveal(context, cards);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CardsProvider>();
    final theme = Theme.of(context);
    final cards = _filter == null
        ? provider.collection
        : provider.collection.where((c) => c.rarity == _filter).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Cartes')),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
            sliver: SliverList.list(
              children: [
                _DailyDrawCard(
                  drewToday: provider.drewToday,
                  onDraw: provider.canDrawDaily ? _drawDaily : null,
                ),
                const SizedBox(height: 16),
                Text('Boutique', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final pack in CardPack.values)
                      _PackTile(
                        pack: pack,
                        onBuy: provider.busy ? null : () => _buy(pack),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Ma collection  ${provider.distinctCount}'
                  '${provider.totalCards == null ? '' : ' / ${provider.totalCards}'}',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Toutes'),
                      selected: _filter == null,
                      onSelected: (_) => setState(() => _filter = null),
                    ),
                    for (final r in Rarity.values.reversed)
                      ChoiceChip(
                        label: Text(r.label),
                        avatar: CircleAvatar(
                          backgroundColor: r.color,
                          radius: 6,
                        ),
                        selected: _filter == r,
                        onSelected: (_) => setState(() => _filter = r),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          if (cards.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  provider.collection.isEmpty
                      ? 'Aucune carte pour le moment : tirez votre carte du jour !'
                      : 'Aucune carte de cette rareté.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 180,
                  childAspectRatio: 0.72,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: cards.length,
                itemBuilder: (context, i) {
                  final card = cards[i];
                  return FadeSlideIn(
                    index: i,
                    child: PlayingCard(
                      character: card.character,
                      rarity: card.rarity,
                      count: card.count,
                      heroTag: 'card-${card.character.id}',
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _DailyDrawCard extends StatelessWidget {
  final bool drewToday;

  /// null pendant un tirage ou un paiement : bouton désactivé.
  final VoidCallback? onDraw;

  const _DailyDrawCard({required this.drewToday, required this.onDraw});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const FaIcon(FontAwesomeIcons.gift, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Carte du jour', style: theme.textTheme.titleMedium),
                  Text(
                    drewToday
                        ? "Déjà tirée aujourd'hui."
                        : 'Une carte gratuite chaque jour.',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            FilledButton(
              onPressed: onDraw,
              child: Text(drewToday ? 'Revenez demain' : 'Tirer ma carte'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PackTile extends StatelessWidget {
  final CardPack pack;
  final VoidCallback? onBuy;

  const _PackTile({required this.pack, required this.onBuy});

  /// Petit bandeau d'accroche sur les plus gros packs.
  String? get _ribbon => switch (pack) {
    CardPack.small => null,
    CardPack.medium => 'Populaire',
    CardPack.large => 'Méga pack',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ribbon = _ribbon;

    return SizedBox(
      width: 210,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onBuy,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
                child: Column(
                  children: [
                    CardPackStack(pack: pack),
                    const SizedBox(height: 12),
                    Text(
                      '${pack.size} cartes',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${pack.unitPriceLabel} / carte',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: onBuy,
                        icon: const Icon(Icons.shopping_cart),
                        label: Text(pack.priceLabel),
                      ),
                    ),
                  ],
                ),
              ),
              if (ribbon != null)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: pack == CardPack.large
                          ? Rarity.legendary.color
                          : Rarity.epic.color,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(12),
                      ),
                    ),
                    child: Text(
                      ribbon,
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
