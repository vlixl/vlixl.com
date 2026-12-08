import 'package:flutter/semantics.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';

import 'pages/routes.dart';
import 'player/media_session.dart';
import 'player/player_controller.dart';
import 'theme/theme.dart';

void main() {
  // Clean addresses (vlixl.com/writing) instead of vlixl.com/#/writing.
  // The Cloudflare Worker answers any address it has no file for with the
  // app (see wrangler.jsonc), so these load directly too.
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

  /// Lock screen and media key controls for the player.
  late final _session = MediaSessionBridge(_player);

  @override
  void initState() {
    super.initState();
    _session; // Start it now, not when first read.
  }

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
        onGenerateRoute: Routes.generate,
      ),
    );
  }
}
