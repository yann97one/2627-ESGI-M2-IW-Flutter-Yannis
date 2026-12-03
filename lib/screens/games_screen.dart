import 'package:material_ui/material_ui.dart';

import 'blur_game_screen.dart';
import 'game_screen.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Jeux'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.search), text: 'Indices'),
              Tab(icon: Icon(Icons.blur_on), text: 'Image floutée'),
            ],
          ),
        ),
        body: const TabBarView(children: [GameScreen(), BlurGameScreen()]),
      ),
    );
  }
}
