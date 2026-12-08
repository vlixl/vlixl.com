import 'package:material_ui/material_ui.dart';

import '../player/player_bar.dart';
import '../sections/about.dart';
import '../sections/contact.dart';
import '../sections/hero.dart';
import '../sections/music.dart';
import '../sections/work.dart';
import '../theme/palette.dart';
import '../widgets/backdrop.dart';
import '../widgets/nav_bar.dart';

/// The one-page site: sections stacked in a scroll view, with the nav bar on
/// top and the player docked at the bottom.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _scrollTime = Duration(milliseconds: 900);

  final _scroll = ScrollController();

  /// Nav links, in page order, each paired with the section it points to.
  late final _sections = <(NavItem, Widget)>[
    (NavItem('About', Palette.violet), const AboutSection()),
    (NavItem('Work', Palette.blue), const WorkSection()),
    (NavItem('Music', Palette.pink), const MusicSection()),
    (NavItem('Contact', Palette.orange), const ContactSection()),
  ];

  /// Height of the frosted nav bar, so a section's top isn't hidden under it.
  static const _navHeight = 64.0;

  void _goTo(NavItem item) {
    final box = item.key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !_scroll.hasClients) return;
    final top = box.localToGlobal(Offset.zero).dy + _scroll.offset;
    _scroll.animateTo(
      (top - _navHeight).clamp(0, _scroll.position.maxScrollExtent),
      duration: _scrollTime,
      curve: Curves.easeInOutCubic,
    );
  }

  void _toTop() =>
      _scroll.animateTo(0, duration: _scrollTime, curve: Curves.easeInOutCubic);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: Backdrop(scroll: _scroll)),
          SingleChildScrollView(
            controller: _scroll,
            child: Column(
              children: [
                HeroSection(
                  onWork: () => _goTo(_sections[1].$1),
                  onMusic: () => _goTo(_sections[2].$1),
                ),
                for (final (item, section) in _sections)
                  KeyedSubtree(key: item.key, child: section),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: NavBar(
              scroll: _scroll,
              items: [for (final (item, _) in _sections) item],
              onTap: _goTo,
              onLogo: _toTop,
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Center(child: PlayerBar()),
          ),
        ],
      ),
    );
  }
}
