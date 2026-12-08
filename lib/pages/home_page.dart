import 'package:material_ui/material_ui.dart';

import '../player/player_bar.dart';
import '../sections/about.dart';
import '../sections/contact.dart';
import '../sections/discography.dart';
import '../sections/featured.dart';
import '../sections/hero.dart';
import '../sections/lab.dart';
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
    (NavItem('Music', Palette.blue), const FeaturedSection()),
    (NavItem('Releases', Palette.sky), const DiscographySection()),
    (NavItem('About', Palette.violet), const AboutSection()),
    (NavItem('Next', Palette.orange), const LabSection()),
    (NavItem('Contact', Palette.pink), const ContactSection()),
  ];

  void _goTo(NavItem item) {
    final ctx = item.key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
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
                HeroSection(onExplore: () => _goTo(_sections.first.$1)),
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
