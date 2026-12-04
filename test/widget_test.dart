import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:rick_and_morty_index/providers/cards_provider.dart';
import 'package:rick_and_morty_index/providers/favorites_provider.dart';

import 'package:rick_and_morty_index/main.dart';

void main() {
  testWidgets("L'application démarre", (tester) async {
    // Favoris et cartes sans SQLite : le test ne touche pas à la vraie base.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => FavoritesProvider.inMemory()),
          ChangeNotifierProvider(create: (_) => CardsProvider.inMemory()),
        ],
        child: const App(),
      ),
    );
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
