import 'package:material_ui/material_ui.dart';

import '../player/player_bar.dart';
import '../sections/contact.dart';
import '../widgets/backdrop.dart';
import '../widgets/nav_bar.dart';
import 'routes.dart';

export '../widgets/nav_bar.dart' show Nav;
export 'routes.dart' show Routes, SitePage;

/// What every page shares: the shape backdrop, the nav bar on top, the
/// contact section at the bottom and the player docked over it all.
///
/// [build] gets this shell's state, for section keys and scrolling.
class PageShell extends StatefulWidget {
  const PageShell({
    super.key,
    required this.page,
    required this.build,
    this.darkTop = false,
    this.backdrop = true,
  });

  /// Which page this is.
  final SitePage page;

  /// Whether the page opens on a dark photo, so the nav starts out white.
  final bool darkTop;

  /// Whether to draw the colored shapes behind the page. Off for reading.
  final bool backdrop;

  final List<Widget> Function(PageShellState shell) build;

  @override
  State<PageShell> createState() => PageShellState();
}

class PageShellState extends State<PageShell> {
  static const _scrollTime = Duration(milliseconds: 900);

  /// Height of the frosted nav bar, so a section's top isn't hidden under it.
  static const _navHeight = 64.0;

  /// Set before going back to the home page, which then scrolls to [to]
  /// there (or to the top, when [to] is null).
  static final _pending = ValueNotifier<({Nav? to})?>(null);

  final scroll = ScrollController();

  /// Ticks when the page's length changes (say, once the writing loads), so
  /// the highlighted nav link is worked out again without a scroll.
  final _resized = ValueNotifier(0);

  /// Marks the sections the nav scrolls to: About and Work on the home
  /// page, Contact on every page.
  final _keys = {for (final n in Nav.values) n: GlobalKey()};

  /// Key to put on the section [nav] scrolls to.
  GlobalKey keyFor(Nav nav) => _keys[nav]!;

  bool get _home => widget.page == SitePage.home;

  /// The page's own nav link, if it has one.
  Nav? get _pageNav => switch (widget.page) {
    SitePage.home => null,
    SitePage.music || SitePage.song => Nav.music,
    SitePage.writing || SitePage.reading => Nav.writing,
  };

  @override
  void initState() {
    super.initState();
    if (_home) {
      _pending.addListener(_onPending);
      // The home page is only built once its loading screen is done, which
      // can be after a nav link on another page asked to come back here.
      if (_pending.value != null) _onPending();
    }
  }

  @override
  void dispose() {
    _pending.removeListener(_onPending);
    scroll.dispose();
    _resized.dispose();
    super.dispose();
  }

  Future<void> _onPending() async {
    final pending = _pending.value;
    if (pending == null) return;
    _pending.value = null;
    // Let the page on top finish leaving first.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final to = pending.to;
    if (to == null) {
      if (mounted) scrollToTop();
      return;
    }
    // If the site was opened straight onto another page, the home page may
    // still be behind its loading screen, so wait for the section to exist.
    for (var i = 0; i < 30 && mounted; i++) {
      if (keyFor(to).currentContext != null) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        if (mounted) scrollTo(to);
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  /// Scrolls so the section for [nav] sits just under the nav bar.
  void scrollTo(Nav nav) {
    final box = keyFor(nav).currentContext?.findRenderObject() as RenderBox?;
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

  /// The nav link to highlight: the section in view, or else this page.
  Nav? _current() {
    // A section counts as in view once its top passes 40% down the screen.
    final line = MediaQuery.sizeOf(context).height * 0.4;
    bool reached(Nav nav) {
      final box = keyFor(nav).currentContext?.findRenderObject();
      return box is RenderBox &&
          box.attached &&
          box.localToGlobal(Offset.zero).dy <= line;
    }

    if (reached(Nav.contact)) return Nav.contact;
    if (_home) {
      if (reached(Nav.work)) return Nav.work;
      if (reached(Nav.about)) return Nav.about;
    }
    return _pageNav;
  }

  /// Goes back to the home page, then scrolls to [to] there.
  void _backHome(Nav? to) {
    _pending.value = (to: to);
    Navigator.popUntil(context, (r) => r.isFirst);
  }

  /// Opens one of the other pages, on top of the home page.
  void open(String route) => Routes.open(context, route);

  void _onNav(Nav nav) {
    switch (nav) {
      case Nav.contact:
        scrollTo(nav);
      case Nav.about || Nav.work:
        _home ? scrollTo(nav) : _backHome(nav);
      case Nav.music || Nav.writing:
        final subpage =
            widget.page == SitePage.reading || widget.page == SitePage.song;
        if (nav == _pageNav && !subpage) {
          scrollToTop();
        } else {
          open(nav == Nav.music ? Routes.music : Routes.writing);
        }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      children: [
        if (widget.backdrop) Positioned.fill(child: Backdrop(scroll: scroll)),
        NotificationListener<ScrollMetricsNotification>(
          onNotification: (_) {
            _resized.value++;
            return false;
          },
          child: SingleChildScrollView(
            controller: scroll,
            child: Column(
              children: [
                ...widget.build(this),
                KeyedSubtree(
                  key: keyFor(Nav.contact),
                  child: const ContactSection(),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          // The one place that follows scrolling for the nav: whether it's
          // frosted, and which link is highlighted.
          child: ListenableBuilder(
            listenable: Listenable.merge([scroll, _resized]),
            builder: (context, _) => NavBar(
              frosted:
                  !widget.darkTop || (scroll.hasClients && scroll.offset > 40),
              current: _current(),
              onTap: _onNav,
              onLogo: () => _home ? scrollToTop() : _backHome(null),
            ),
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
