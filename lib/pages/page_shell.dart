import 'package:material_ui/material_ui.dart';

import '../player/player_bar.dart';
import '../widgets/backdrop.dart';
import '../widgets/nav_bar.dart';

/// What every page shares: the shape backdrop, the nav bar on top and the
/// player docked at the bottom, around a scrolling column of [children].
class PageShell extends StatelessWidget {
  const PageShell({
    super.key,
    required this.scroll,
    required this.items,
    required this.onNav,
    required this.onLogo,
    required this.children,
  });

  final ScrollController scroll;
  final List<NavItem> items;
  final ValueChanged<NavItem> onNav;
  final VoidCallback onLogo;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      children: [
        Positioned.fill(child: Backdrop(scroll: scroll)),
        SingleChildScrollView(
          controller: scroll,
          child: Column(children: children),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: NavBar(
            scroll: scroll,
            items: items,
            onTap: onNav,
            onLogo: onLogo,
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

/// Smooth scrolling to a section on a page that owns a [scroll] controller.
mixin SectionScroll<T extends StatefulWidget> on State<T> {
  static const _scrollTime = Duration(milliseconds: 900);

  /// Height of the frosted nav bar, so a section's top isn't hidden under it.
  static const _navHeight = 64.0;

  final scroll = ScrollController();

  /// Scrolls so the widget holding [key] sits just under the nav bar.
  void scrollToKey(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !scroll.hasClients) return;
    final top = box.localToGlobal(Offset.zero).dy + scroll.offset;
    scroll.animateTo(
      (top - _navHeight).clamp(0, scroll.position.maxScrollExtent),
      duration: _scrollTime,
      curve: Curves.easeInOutCubic,
    );
  }

  void scrollToTop() =>
      scroll.animateTo(0, duration: _scrollTime, curve: Curves.easeInOutCubic);

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }
}
