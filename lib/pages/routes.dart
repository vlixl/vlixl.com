import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../data/writing.dart';
import 'home_page.dart';
import 'music_page.dart';
import 'reading_page.dart';
import 'song_page.dart';
import 'splash.dart';
import 'writing_page.dart';

/// The site's pages.
enum SitePage { home, music, song, writing, reading }

/// Every page's address, in one place: what each address shows and what
/// the browser tab says.
abstract final class Routes {
  static const home = '/';
  static const music = '/music';
  static const writing = '/writing';

  /// One piece of writing.
  static String work(String slug) => '$writing/$slug';

  /// One song.
  static String song(String slug) => '$music/$slug';

  /// Opens [route] on top of the home page (so Back and the nav lead home).
  static void open(BuildContext context, String route) =>
      Navigator.pushNamedAndRemoveUntil(context, route, (r) => r.isFirst);

  /// Which page an address is, and for a piece of writing, its slug. Null
  /// for an address that isn't a page.
  static (SitePage, String?)? parse(String? name) => switch (_path(name)) {
    home => (SitePage.home, null),
    music => (SitePage.music, null),
    writing => (SitePage.writing, null),
    final n when n.startsWith('$music/') => (
      SitePage.song,
      n.substring(music.length + 1),
    ),
    final n when n.startsWith('$writing/') => (
      SitePage.reading,
      n.substring(writing.length + 1),
    ),
    _ => null,
  };

  /// The address without any `?…` or `#…` on the end, like the `?fbclid=…`
  /// Facebook adds to shared links.
  static String _path(String? name) {
    final path = Uri.tryParse(name ?? home)?.path ?? home;
    return path.isEmpty ? home : path;
  }

  /// Builds the page for an address. Give to `MaterialApp.onGenerateRoute`.
  static Route<dynamic>? generate(RouteSettings settings) {
    final parsed = parse(settings.name);
    if (parsed == null) return null;
    final (page, slug) = parsed;
    return MaterialPageRoute(
      settings: settings,
      builder: (_) => switch (page) {
        SitePage.home => const SplashGate(child: HomePage()),
        SitePage.music => const MusicPage(),
        SitePage.song => SongPage(slug: slug!),
        SitePage.writing => const WritingPage(),
        SitePage.reading => ReadingPage(slug: slug!),
      },
    );
  }
}

/// Names the browser tab after whichever page is on top.
class TabTitles extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _show(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _show(previousRoute);

  // No didRemove: pages are only removed from under a page being opened
  // (see PageShellState.open), and that page's push already set the title.

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _show(newRoute);

  Future<void> _show(Route<dynamic>? route) async {
    final (page, slug) =
        Routes.parse(route?.settings.name) ?? (SitePage.home, null);
    final title = switch (page) {
      SitePage.home => 'vlixl — Valentin Avren',
      SitePage.music => 'Music — vlixl',
      SitePage.song => '${Content.releaseAt(slug!)?.title ?? 'Music'} — vlixl',
      SitePage.writing => 'Writing — vlixl',
      SitePage.reading => '${await _workTitle(slug!)} — vlixl',
    };
    // Another page may have come on top while the writing loaded.
    if (page == SitePage.reading && route?.isCurrent == false) return;
    await SystemChrome.setApplicationSwitcherDescription(
      ApplicationSwitcherDescription(label: title),
    );
  }

  static Future<String> _workTitle(String slug) async {
    final works = await Writing.all();
    return works.where((w) => w.slug == slug).firstOrNull?.title ?? 'Writing';
  }
}
