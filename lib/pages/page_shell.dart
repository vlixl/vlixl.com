import 'package:material_ui/material_ui.dart';

import 'package:flutter/services.dart';

import '../data/writing.dart';
import '../player/player_bar.dart';
import '../sections/contact.dart';
import '../theme/palette.dart';
import '../widgets/backdrop.dart';
import '../widgets/nav_bar.dart';

/// The site's pages, for the nav to know where it is.
enum SitePage { home, music, writing, reading }

/// Route names.
abstract final class Routes {
  static const home = '/';
  static const music = '/music';
  static const writing = '/writing';

  /// One piece of writing.
  static String work(String slug) => '/writing/$slug';
}

/// Names the browser tab after whichever page is on top.
class TabTitles extends NavigatorObserver {
  static const _site = 'vlixl — Valentin Avren';

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _show(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _show(previousRoute);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _show(previousRoute);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _show(newRoute);

  Future<void> _show(Route<dynamic>? route) async {
    final name = route?.settings.name ?? Routes.home;
    var title = _site;
    if (name == Routes.music) {
      title = 'Music — vlixl';
    } else if (name == Routes.writing) {
      title = 'Writing — vlixl';
    } else if (name.startsWith('${Routes.writing}/')) {
      final slug = name.substring(Routes.writing.length + 1);
      final works = await Writing.all();
      final work = works.where((w) => w.slug == slug).firstOrNull;
      title = '${work?.title ?? 'Writing'} — vlixl';
      // Another page may have come on top while the list loaded.
      if (route?.isCurrent == false) return;
    }
    await SystemChrome.setApplicationSwitcherDescription(
      ApplicationSwitcherDescription(label: title),
    );
  }
}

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

  /// Whether to draw the colored shapes behind the page. Off for reading.
  final bool backdrop;

  /// Which page this is.
  final SitePage page;

  /// Whether the page opens on a dark photo, so the nav starts out white.
  final bool darkTop;

  final List<Widget> Function(PageShellState shell) build;

  @override
  State<PageShell> createState() => PageShellState();
}

class PageShellState extends State<PageShell> {
  static const _scrollTime = Duration(milliseconds: 900);

  /// Height of the frosted nav bar, so a section's top isn't hidden under it.
  static const _navHeight = 64.0;

  /// Set before going back to the home page, which then scrolls there.
  static final _pending = ValueNotifier<String?>(null);

  final scroll = ScrollController();

  late final _items = [
    NavItem('About', Palette.violet),
    NavItem('Work', Palette.blue),
    NavItem('Music', Palette.pink),
    NavItem('Writing', Palette.amber),
    NavItem('Contact', Palette.orange),
  ];

  NavItem _item(String label) => _items.firstWhere((i) => i.label == label);

  /// Key to put on the section the [label] nav link scrolls to.
  GlobalKey keyFor(String label) => _item(label).key;

  bool get _home => widget.page == SitePage.home;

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
    super.dispose();
  }

  Future<void> _onPending() async {
    final label = _pending.value;
    if (label == null) return;
    _pending.value = null;
    // Let the page on top finish leaving first. If the site was opened
    // straight onto another page, the home page may still be behind its
    // loading screen, so wait for the section to exist.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (label == 'top') {
      if (mounted) scrollToTop();
      return;
    }
    for (var i = 0; i < 30 && mounted; i++) {
      if (keyFor(label).currentContext != null) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        if (mounted) scrollTo(label);
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  /// Scrolls so the section for [label] sits just under the nav bar.
  void scrollTo(String label) {
    final box = keyFor(label).currentContext?.findRenderObject() as RenderBox?;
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

  /// Goes back to the home page, then scrolls to [label] there.
  void _backHome(String label) {
    _pending.value = label;
    Navigator.popUntil(context, (r) => r.isFirst);
  }

  /// Opens one of the other pages, on top of the home page.
  void open(String route) =>
      Navigator.pushNamedAndRemoveUntil(context, route, (r) => r.isFirst);

  void _onNav(NavItem item) {
    switch (item.label) {
      case 'Contact':
        scrollTo('Contact');
      case 'About' || 'Work':
        _home ? scrollTo(item.label) : _backHome(item.label);
      case 'Music':
        widget.page == SitePage.music ? scrollToTop() : open(Routes.music);
      case 'Writing':
        widget.page == SitePage.writing ? scrollToTop() : open(Routes.writing);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      children: [
        if (widget.backdrop) Positioned.fill(child: Backdrop(scroll: scroll)),
        SingleChildScrollView(
          controller: scroll,
          child: Column(
            children: [
              ...widget.build(this),
              KeyedSubtree(
                key: keyFor('Contact'),
                child: const ContactSection(),
              ),
            ],
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: NavBar(
            scroll: scroll,
            items: _items,
            onTap: _onNav,
            onLogo: () => _home ? scrollToTop() : _backHome('top'),
            light: !widget.darkTop,
            current: switch (widget.page) {
              SitePage.home => null,
              SitePage.music => 'Music',
              SitePage.writing || SitePage.reading => 'Writing',
            },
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
