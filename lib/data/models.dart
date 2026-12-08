import 'package:material_ui/material_ui.dart';

class Track {
  const Track({required this.title, required this.duration, this.audioUrl});

  final String title;
  final Duration duration;

  /// URL or asset path of the audio file, e.g. 'assets/music/prism.mp3'.
  /// When null the player runs in preview mode (animated, no sound).
  final String? audioUrl;
}

class Release {
  const Release({
    required this.title,
    required this.type,
    required this.year,
    required this.colors,
    required this.tracks,
    this.blurb = '',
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
  final List<Track> tracks;
  final String blurb;
  final String? coverAsset;

  /// Platform name → URL (Spotify, Bandcamp, …).
  final Map<String, String> links;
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
