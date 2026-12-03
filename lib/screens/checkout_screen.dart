import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/card_pack.dart';
import '../models/collected_card.dart';
import '../providers/cards_provider.dart';

/// Écran de paiement d'un pack. Le paiement est simulé : aucun débit.
///
/// Renvoie (Navigator.pop) les cartes obtenues, ou null si on quitte.
class CheckoutScreen extends StatefulWidget {
  final CardPack pack;

  const CheckoutScreen({super.key, required this.pack});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _paying = false;

  Future<void> _pay() async {
    setState(() => _paying = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final cards = await context.read<CardsProvider>().buyPack(widget.pack);
      if (!mounted) return;
      if (cards.isEmpty) {
        setState(() => _paying = false);
        messenger.showSnackBar(
          const SnackBar(content: Text('Paiement refusé.')),
        );
        return;
      }
      Navigator.pop<List<DrawnCard>>(context, cards);
    } catch (e) {
      if (!mounted) return;
      setState(() => _paying = false);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Tirage impossible, vérifiez votre connexion.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pack = widget.pack;

    return PopScope(
      // Pas de retour arrière pendant le paiement.
      canPop: !_paying,
      child: Scaffold(
        appBar: AppBar(title: const Text('Paiement')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                Card(
                  color: theme.colorScheme.tertiaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: theme.colorScheme.onTertiaryContainer,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Paiement simulé — aucun débit, '
                            'aucune donnée bancaire demandée.',
                            style: TextStyle(
                              color: theme.colorScheme.onTertiaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Récapitulatif',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        _Line(label: pack.label, value: pack.priceLabel),
                        _Line(
                          label: 'Prix par carte',
                          value: pack.unitPriceLabel,
                        ),
                        const Divider(height: 24),
                        _Line(
                          label: 'Total',
                          value: pack.priceLabel,
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _paying ? null : _pay,
                  icon: _paying
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.lock),
                  label: Text(
                    _paying
                        ? 'Paiement en cours...'
                        : 'Payer ${pack.priceLabel}',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _Line({required this.label, required this.value, this.bold = false});

  @override
  Widget build(BuildContext context) {
    final style = bold ? const TextStyle(fontWeight: FontWeight.bold) : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
