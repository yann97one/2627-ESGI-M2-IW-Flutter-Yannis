import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:rick_and_morty_index/screens/games_screen.dart';

import '../providers/favorites_provider.dart';
import 'cards_screen.dart';
import 'characters_screen.dart';
import 'favorites_screen.dart';
import 'locations_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const _pages = [
    CharactersScreen(),
    LocationsScreen(),
    GamesScreen(),
    CardsScreen(),
    FavoritesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final count = context.watch<FavoritesProvider>().count;

    final destinations = [
      const NavigationDestination(
        icon: FaIcon(FontAwesomeIcons.person),
        selectedIcon: FaIcon(FontAwesomeIcons.person),
        label: 'Personnages',
      ),
      const NavigationDestination(
        icon: FaIcon(FontAwesomeIcons.globe),
        selectedIcon: FaIcon(FontAwesomeIcons.globe),
        label: 'Lieux',
      ),
      const NavigationDestination(
        icon: FaIcon(FontAwesomeIcons.gamepad),
        selectedIcon: FaIcon(FontAwesomeIcons.gamepad),
        label: 'Jeux',
      ),
      const NavigationDestination(
        icon: FaIcon(FontAwesomeIcons.clone),
        selectedIcon: FaIcon(FontAwesomeIcons.clone),
        label: 'Cartes',
      ),
      NavigationDestination(
        icon: Badge(
          isLabelVisible: count > 0,
          label: Text('$count'),
          child: const FaIcon(FontAwesomeIcons.heart),
        ),
        selectedIcon: const FaIcon(FontAwesomeIcons.heart),
        label: 'Favoris',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;
        // IndexedStack garde l'état de chaque onglet (scroll, recherche...).
        final body = IndexedStack(index: _index, children: _pages);

        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: (i) => setState(() => _index = i),
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final d in destinations)
                      NavigationRailDestination(
                        icon: d.icon,
                        selectedIcon: d.selectedIcon,
                        label: Text(d.label),
                      ),
                  ],
                ),
                Expanded(child: body),
              ],
            ),
          );
        }

        return Scaffold(
          body: body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: destinations,
          ),
        );
      },
    );
  }
}
