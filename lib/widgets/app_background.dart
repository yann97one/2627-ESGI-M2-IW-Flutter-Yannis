import 'package:material_ui/material_ui.dart'; // même import que dans le reste du projet

import '../theme/app_theme.dart'; // RickMortyColors

/// Image de fond assombrie pour garder le texte lisible.
class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/background.png',
          fit: BoxFit.cover,
          // Si le fichier manque, l'app reste utilisable sur fond uni.
          errorBuilder: (context, error, stack) =>
              const ColoredBox(color: RickMortyColors.space),
        ),
        ColoredBox(color: RickMortyColors.space.withValues(alpha: 0.82)),
        child,
      ],
    );
  }
}
