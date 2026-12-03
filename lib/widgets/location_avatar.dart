// lib/widgets/location_avatar.dart

import 'package:material_ui/material_ui.dart'; // même import que dans le reste du projet
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../theme/app_theme.dart'; // RickMortyColors

/// Pastille avec une icône choisie selon le type du lieu.
class LocationAvatar extends StatelessWidget {
  final String type;
  final double size;

  const LocationAvatar({super.key, required this.type, this.size = 44});

  // L'ordre compte : la première clé contenue dans le type gagne.
  static const _icons = <String, FaIconData>{
    'space station': FontAwesomeIcons.satellite,
    'microverse': FontAwesomeIcons.microscope,
    'miniverse': FontAwesomeIcons.microscope,
    'teenyverse': FontAwesomeIcons.microscope,
    'dimension': FontAwesomeIcons.atom,
    'cluster': FontAwesomeIcons.meteor,
    'asteroid': FontAwesomeIcons.meteor,
    'resort': FontAwesomeIcons.umbrellaBeach,
    'fantasy': FontAwesomeIcons.dragon,
    'dream': FontAwesomeIcons.cloudMoon,
    'nightmare': FontAwesomeIcons.ghost,
    'game': FontAwesomeIcons.gamepad,
    'arcade': FontAwesomeIcons.gamepad,
    'tv': FontAwesomeIcons.tv,
    'daycare': FontAwesomeIcons.baby,
    'menagerie': FontAwesomeIcons.paw,
    'customs': FontAwesomeIcons.passport,
    'box': FontAwesomeIcons.box,
    'hell': FontAwesomeIcons.fire,
    'planet': FontAwesomeIcons.earthAmericas,
  };

  FaIconData get _icon {
    final t = type.toLowerCase();
    for (final entry in _icons.entries) {
      if (t.contains(entry.key)) return entry.value;
    }
    return FontAwesomeIcons.userAstronaut; // type inconnu ou vide
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: RickMortyColors.portalGreen.withValues(alpha: 0.18),
        border: Border.all(color: RickMortyColors.portalGreen, width: 1.5),
      ),
      child: FaIcon(
        _icon,
        size: size * 0.42,
        color: RickMortyColors.portalGreen,
      ),
    );
  }
}
