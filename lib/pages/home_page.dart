import 'package:material_ui/material_ui.dart';

import '../sections/about.dart';
import '../sections/contact.dart';
import '../sections/hero.dart';
import '../sections/work.dart';
import '../theme/palette.dart';
import '../widgets/nav_bar.dart';
import 'music_page.dart';
import 'page_shell.dart';

/// The landing page: hero, about and work, then contact. Music has its own
/// page.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SectionScroll {
  final _about = NavItem('About', Palette.violet);
  final _work = NavItem('Work', Palette.blue);
  final _music = NavItem('Music', Palette.pink);
  final _contact = NavItem('Contact', Palette.orange);

  void _onNav(NavItem item) {
    if (item == _music) {
      _openMusic();
    } else {
      scrollToKey(item.key);
    }
  }

  /// Opens the music page. Picking About, Work or Contact there comes back
  /// here and scrolls to that section.
  Future<void> _openMusic() async {
    final label = await Navigator.pushNamed<String>(context, MusicPage.route);
    if (label == null || !mounted) return;
    final item = [_about, _work, _contact].firstWhere((i) => i.label == label);
    // Wait for the page to finish coming back before scrolling.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (mounted) scrollToKey(item.key);
  }

  @override
  Widget build(BuildContext context) => PageShell(
    scroll: scroll,
    items: [_about, _work, _music, _contact],
    onNav: _onNav,
    onLogo: scrollToTop,
    children: [
      HeroSection(onWork: () => scrollToKey(_work.key), onMusic: _openMusic),
      KeyedSubtree(key: _about.key, child: const AboutSection()),
      KeyedSubtree(key: _work.key, child: const WorkSection()),
      KeyedSubtree(key: _contact.key, child: const ContactSection()),
    ],
  );
}
