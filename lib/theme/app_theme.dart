import 'package:material_ui/material_ui.dart'; // même import que dans le reste du projet

class RickMortyColors {
  static const portalGreen = Color(0xFF97CE4C); // portail / logo
  static const rickHair = Color(0xFF8ED1E8); // cheveux de Rick
  static const mortyYellow = Color(0xFFF4E04D); // t-shirt de Morty
  static const space = Color(0xFF0E1621); // fond (espace sombre)
  static const surface = Color(0xFF1B2733); // cartes
  static const alive = Color(0xFF55CC44);
  static const dead = Color(0xFFD63D2E);
}

ThemeData buildTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: RickMortyColors.portalGreen,
        brightness: Brightness.dark,
      ).copyWith(
        primary: RickMortyColors.portalGreen,
        onPrimary: Colors.black,
        secondary: RickMortyColors.rickHair,
        tertiary: RickMortyColors.mortyYellow,
        surface: RickMortyColors.surface,
        error: RickMortyColors.dead,
      );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.transparent,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: RickMortyColors.portalGreen,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: RickMortyColors.surface,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
