import 'package:material_ui/material_ui.dart';

import '../sections/about.dart';
import '../sections/hero.dart';
import '../sections/more.dart';
import '../sections/work.dart';
import 'page_shell.dart';

/// The landing page: hero, about and work, then a taste of the music and
/// writing, which have their own pages.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => PageShell(
    page: SitePage.home,
    darkTop: true,
    build: (shell) => [
      HeroSection(
        onWork: () => shell.scrollTo(Nav.work),
        onMusic: () => Routes.open(context, Routes.music),
      ),
      KeyedSubtree(key: shell.keyFor(Nav.about), child: const AboutSection()),
      KeyedSubtree(key: shell.keyFor(Nav.work), child: const WorkSection()),
      MoreSection(
        onMusic: () => Routes.open(context, Routes.music),
        onWriting: () => Routes.open(context, Routes.writing),
        onRead: (slug) => Routes.open(context, Routes.work(slug)),
      ),
    ],
  );
}
