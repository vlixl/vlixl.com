import 'package:material_ui/material_ui.dart';

import 'slug.dart';

/// One piece of music: a single track with its own cover.
class Release {
  const Release({
    required this.title,
    required this.type,
    required this.year,
    required this.colors,
    required this.duration,
    required this.audioUrl,
    this.summary = '',
    this.blurb = '',
    this.instruments = '',
    this.coverAsset,
    this.links = const {},
  });

  final String title;
  final String type; // Single, EP, Album…
  final int year;

  /// The two colors of the placeholder cover gradient (used when
  /// [coverAsset] is null). The first is also the release's accent color.
  final List<Color> colors;
  Color get color => colors.first;
  final Duration duration;

  /// Asset path or URL of the audio file, e.g. 'assets/music/Echo.mp3'.
  final String audioUrl;

  /// One line that sums up the piece: the heading of "About this piece" on
  /// its page.
  final String summary;

  /// A few sentences about the piece, under [summary].
  final String blurb;

  /// What it's written for, like "Piano" or "Orchestra".
  final String instruments;
  final String? coverAsset;

  /// Platform name → URL (Spotify, Bandcamp, …).
  final Map<String, String> links;

  /// Its page's address: `/music/<slug>`.
  String get slug => slugify(title);
}

class SocialLink {
  const SocialLink(this.name, this.url, this.icon, this.color);
  final String name;
  final String url;
  final IconData icon;
  final Color color;
}

/// One side of what you do, for the about section.
class Facet {
  const Facet(this.title, this.text, this.icon, this.color);
  final String title;
  final String text;
  final IconData icon;
  final Color color;
}

/// A piece of computer science or machine learning work.
class Project {
  const Project({
    required this.title,
    required this.text,
    required this.icon,
    required this.color,
    this.tags = const [],
    this.url,
  });

  final String title;
  final String text;
  final IconData icon;
  final Color color;
  final List<String> tags;

  /// Where the project lives (repo, paper, demo). Null shows it as "soon".
  final String? url;
}
