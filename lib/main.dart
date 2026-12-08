import 'package:flutter/semantics.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';

import 'pages/home_page.dart';
import 'pages/music_page.dart';
import 'pages/page_shell.dart';
import 'pages/reading_page.dart';
import 'pages/writing_page.dart';
import 'pages/splash.dart';
import 'player/player_controller.dart';
import 'theme/theme.dart';

void main() {
  // Clean addresses (vlixl.com/writing) instead of vlixl.com/#/writing.
  // Cloudflare Pages serves the site for any address it doesn't have a file
  // for, so these load directly too.
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  // Always build the text layer screen readers and search engines read,
  // instead of waiting for a screen reader to ask for it.
  SemanticsBinding.instance.ensureSemantics();
  runApp(const VlixlApp());
}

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
        navigatorObservers: [TabTitles()],
        routes: {
          Routes.home: (_) => const SplashGate(child: HomePage()),
          Routes.music: (_) => const MusicPage(),
          Routes.writing: (_) => const WritingPage(),
        },
        // One piece of writing: /writing/<slug>.
        onGenerateRoute: (settings) {
          final name = settings.name ?? '';
          if (!name.startsWith('${Routes.writing}/')) return null;
          return MaterialPageRoute(
            settings: settings,
            builder: (_) =>
                ReadingPage(slug: name.substring(Routes.writing.length + 1)),
          );
        },
      ),
    );
  }
}
