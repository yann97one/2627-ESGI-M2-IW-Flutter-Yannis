import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart'; // même import que dans le reste du projet
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart' show databaseFactory;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'providers/cards_provider.dart';
import 'providers/favorites_provider.dart';
import 'screens/home_screen.dart';
import 'services/player_service.dart';
import 'theme/app_theme.dart';
import 'widgets/app_background.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Sur le web, SQLite tourne en WebAssembly (web/sqlite3.wasm)
  // et les données sont gardées dans le navigateur (IndexedDB).
  if (kIsWeb) databaseFactory = databaseFactoryFfiWeb;

  // Joueur anonyme : UUID créé au premier lancement, gardé en local.
  final playerId = await PlayerService.load();

  runApp(
    MultiProvider(
      providers: [
        // load() lit la base ; l'app s'affiche sans attendre.
        ChangeNotifierProvider(create: (_) => FavoritesProvider()..load()),
        ChangeNotifierProvider(
          create: (_) => CardsProvider(playerId: playerId)..load(),
        ),
      ],
      child: const App(),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rick and Morty',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      // Fond posé sous le Navigator : il est derrière tous les écrans,
      // y compris ceux ouverts avec Navigator.push (détail d'un lieu...).
      builder: (context, child) => AppBackground(child: child!),
      home: const HomeScreen(),
    );
  }
}
