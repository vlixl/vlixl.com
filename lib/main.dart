import 'package:material_ui/material_ui.dart';

import 'pages/home_page.dart';
import 'pages/music_page.dart';
import 'pages/splash.dart';
import 'player/player_controller.dart';
import 'theme/theme.dart';

void main() => runApp(const VlixlApp());

class VlixlApp extends StatefulWidget {
  const VlixlApp({super.key});

  @override
  State<VlixlApp> createState() => _VlixlAppState();
}

class _VlixlAppState extends State<VlixlApp> {
  final _player = PlayerController();

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PlayerScope(
      controller: _player,
      child: MaterialApp(
        title: 'vlixl — Valentin Avren',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        // Add new pages here as the site grows (e.g. '/visuals', '/live').
        routes: {
          '/': (_) => const SplashGate(child: HomePage()),
          MusicPage.route: (_) => const MusicPage(),
        },
      ),
    );
  }
}
