import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/card_pack.dart';
import '../models/rarity.dart';
import '../theme/app_theme.dart';

/// Visuel d'un pack : un éventail de vraies cartes à jouer.
///
/// Plus le pack est gros, plus il y a de cartes et plus l'éventail est
/// large. Au survol (souris) ou à l'appui (tactile), l'éventail s'ouvre.
/// La carte du dessus est une carte « mystère » holographique.
class CardPackStack extends StatefulWidget {
  final CardPack pack;

  const CardPackStack({super.key, required this.pack});

  @override
  State<CardPackStack> createState() => _CardPackStackState();
}

class _CardPackStackState extends State<CardPackStack> {
  bool _open = false;

  /// Nombre de cartes dessinées : un aperçu, pas le vrai nombre.
  int get _visibleCards => switch (widget.pack) {
    CardPack.small => 3,
    CardPack.medium => 5,
    CardPack.large => 7,
  };

  /// Lueur derrière le pack : de plus en plus précieuse.
  Color get _glow => switch (widget.pack) {
    CardPack.small => Rarity.rare.color,
    CardPack.medium => Rarity.epic.color,
    CardPack.large => Rarity.legendary.color,
  };

  void _setOpen(bool value) {
    if (_open != value) setState(() => _open = value);
  }

  @override
  Widget build(BuildContext context) {
    final n = _visibleCards;

    return MouseRegion(
      onEnter: (_) => _setOpen(true),
      onExit: (_) => _setOpen(false),
      child: Listener(
        onPointerDown: (_) => _setOpen(true),
        onPointerUp: (_) => _setOpen(false),
        onPointerCancel: (_) => _setOpen(false),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: _open ? 1 : 0),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          builder: (context, open, _) {
            // Angle total de l'éventail, en radians.
            final spread = (0.3 + 0.09 * n) * (1 + 0.3 * open);
            return SizedBox(
              height: 150,
              child: Stack(
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none,
                children: [
                  // Halo coloré derrière les cartes.
                  Positioned(
                    bottom: 10,
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: _glow.withValues(alpha: 0.35 + 0.25 * open),
                            blurRadius: 40,
                            spreadRadius: 6 + 8 * open,
                          ),
                        ],
                      ),
                    ),
                  ),
                  for (var i = 0; i < n; i++)
                    _fanned(
                      index: i,
                      count: n,
                      spread: spread,
                      open: open,
                      // La carte du milieu, au premier plan, est la carte
                      // mystère ; on la dessine donc en dernier.
                      child: const CardBack(
                        width: _cardWidth,
                        height: _cardHeight,
                      ),
                    ),
                  _fanned(
                    index: (n - 1) ~/ 2,
                    count: n,
                    spread: spread,
                    open: open,
                    lift: 8 + 10 * open,
                    child: const _MysteryCard(),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Place une carte dans l'éventail, en tournant autour du bas.
  Widget _fanned({
    required int index,
    required int count,
    required double spread,
    required double open,
    required Widget child,
    double lift = 0,
  }) {
    // t va de -0.5 (carte de gauche) à 0.5 (carte de droite).
    final t = count == 1 ? 0.0 : index / (count - 1) - 0.5;
    final angle = t * spread;
    return Transform.translate(
      offset: Offset(t * (10.0 * count + 16 * open), -lift + 24 * t * t),
      child: Transform.rotate(
        angle: angle,
        alignment: Alignment.bottomCenter,
        child: child,
      ),
    );
  }
}

const _cardWidth = 72.0;
const _cardHeight = 104.0;

/// Dos de carte : motif « portail » vert sur fond d'espace.
/// Sans taille donnée, il prend toute la place disponible.
class CardBack extends StatelessWidget {
  final double? width;
  final double? height;

  const CardBack({super.key, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: RickMortyColors.portalGreen, width: 2),
        gradient: const RadialGradient(
          colors: [Color(0xFF2E5A1C), RickMortyColors.space],
          radius: 0.9,
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Cadre intérieur, comme sur un vrai dos de carte.
          Container(
            margin: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: RickMortyColors.portalGreen.withValues(alpha: 0.4),
              ),
            ),
          ),
          // Le portail suit la taille de la carte.
          FractionallySizedBox(
            widthFactor: 0.55,
            child: FittedBox(
              child: Transform.rotate(
                angle: math.pi / 8,
                child: const Icon(
                  Icons.cyclone,
                  color: RickMortyColors.portalGreen,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Carte du dessus : bord holographique aux couleurs des raretés
/// et un point d'interrogation, pour donner envie de découvrir la suite.
class _MysteryCard extends StatelessWidget {
  const _MysteryCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _cardWidth,
      height: _cardHeight,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: SweepGradient(
          colors: [
            for (final r in Rarity.values.reversed) r.color,
            Rarity.legendary.color,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Rarity.legendary.color.withValues(alpha: 0.5),
            blurRadius: 12,
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1B2733), Color(0xFF3A2A5C), Color(0xFF1B2733)],
          ),
        ),
        alignment: Alignment.center,
        child: ShaderMask(
          shaderCallback: (rect) => LinearGradient(
            colors: [
              Rarity.legendary.color,
              Rarity.epic.color,
              Rarity.rare.color,
            ],
          ).createShader(rect),
          child: const Text(
            '?',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
