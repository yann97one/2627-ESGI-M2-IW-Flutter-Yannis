// lib/widgets/portal_loader.dart

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class PortalLoader extends StatefulWidget {
  const PortalLoader({super.key});

  @override
  State<PortalLoader> createState() => _PortalLoaderState();
}

class _PortalLoaderState extends State<PortalLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose(); // sinon fuite du ticker
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: const Icon(
        Icons.cyclone,
        size: 56,
        color: RickMortyColors.portalGreen,
      ),
    );
  }
}
