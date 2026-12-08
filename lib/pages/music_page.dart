import 'package:material_ui/material_ui.dart';

import '../sections/music.dart';
import 'page_shell.dart';

/// The music page: the piano banner, the featured track and every release.
class MusicPage extends StatelessWidget {
  const MusicPage({super.key});

  @override
  Widget build(BuildContext context) => PageShell(
    page: SitePage.music,
    darkTop: true,
    build: (_) => const [MusicSection()],
  );
}
