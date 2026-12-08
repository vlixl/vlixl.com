// ---------------------------------------------------------------------------
//  SITE CONTENT
//  Everything shown on the site lives here. Edit text, releases and links
//  without touching any layout code.
//
//  Items marked  TODO(vlixl)  are placeholders waiting for your real info.
// ---------------------------------------------------------------------------

import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';
import 'models.dart';

export 'models.dart';

abstract final class Content {
  static const name = 'Valentin Avren';
  static const tagline = 'Code, research, music and writing.';

  /// Full-screen photo on the landing screen.
  static const heroPhoto = 'assets/images/portrait.webp';

  /// Wide photo that opens the music section.
  static const musicPhoto = 'assets/images/piano.webp';

  /// Wide photo that opens the writing page.
  static const writingPhoto = 'assets/images/typewriter.webp';

  static const heroIntro =
      "Hi, I'm Valentin Avren! I study computer science, "
      'enjoy exploring mathematics and machine learning, '
      'and occasionally write music. Welcome to my little '
      'corner of the internet.';

  static const bio = [
    "I'm a computer science student at Universitas Indonesia. "
        "I'm fascinated by how machines learn, and I'd love to "
        'eventually make a career out of researching it.',
    'When I step away from my code, I like composing music '
        'for piano and orchestra. I enjoy experimenting with '
        'melodies, harmonies, and whatever sounds interesting to me.',
    'vlixl is my own little space to share what I make, '
        "what I learn, and whatever I'm curious about next.",
  ];

  /// The sides of what you do, shown as cards in the about section.
  static const facets = <Facet>[
    Facet(
      'Computer science',
      'Studying the foundations: algorithms, systems and software.',
      Icons.terminal_rounded,
      Palette.blue,
    ),
    Facet(
      'Machine learning',
      "Where I'm headed: research into models that learn.",
      Icons.hub_outlined,
      Palette.violet,
    ),
    Facet(
      'Music',
      'Composing and recording for piano and orchestra.',
      Icons.piano_outlined,
      Palette.pink,
    ),
    Facet(
      'Writing',
      'Poems, stories and essays, when the words come.',
      Icons.edit_note_rounded,
      Palette.orange,
    ),
  ];

  static const email = 'vlixl.tech@gmail.com';

  static final releases = <Release>[
    _single('Dear Valentin', 2026, [Palette.pink, Palette.orange], 200),
    _single('Echo', 2025, [_teal, Palette.sky], 212),
    _single('The Last Listener', 2026, [_green, Palette.yellow], 168),
    _single('Arunika', 2026, [Palette.orange, Palette.amber], 216),
    _single('Eternal Twilight', 2026, [Palette.blue, Palette.violet], 178),
    _single('Revived by the Light', 2026, [Palette.violet, Palette.pink], 205),
    _single('Reverie', 2025, [Palette.amber, Palette.yellow], 185),
    _single("Dawn's Ode", 2024, [Palette.sky, Palette.pink], 95),
    _single('Grow Again', 2026, [_teal, _green], 103),
  ];

  /// The track you're proudest of: shown first in the music section, and
  /// what the player starts with.
  static Release get featured =>
      releases.firstWhere((r) => r.title == 'Revived by the Light');

  /// Extra colors next to the palette on the color wheel, for more distinct
  /// cover gradients.
  static const _green = Color(0xFF3DBE5A);
  static const _teal = Color(0xFF12B5A6);

  /// [colors]: two neighboring colors for the placeholder cover gradient.
  /// [summary], [about] and [instruments] fill the song's page; left out,
  /// it says you haven't written about it yet. For example:
  ///
  ///     _single('Echo', 2025, [_teal, Palette.sky], 212,
  ///         summary: 'A piano piece about…',
  ///         about: 'I wrote this when…',
  ///         instruments: 'Piano'),
  static Release _single(
    String title,
    int year,
    List<Color> colors,
    int seconds, {
    String summary = '',
    String about = '',
    String instruments = '',
  }) => Release(
    title: title,
    type: 'Single',
    year: year,
    colors: colors,
    duration: Duration(seconds: seconds),
    audioUrl: 'assets/music/$title.mp3',
    summary: summary,
    blurb: about,
    instruments: instruments,
  );

  /// The release with page address [slug], if there is one.
  static Release? releaseAt(String slug) =>
      releases.where((r) => r.slug == slug).firstOrNull;

  static const socials = <SocialLink>[
    SocialLink(
      'GitHub',
      'https://github.com/vlixl',
      Icons.code_rounded,
      Palette.blue,
    ),
    SocialLink(
      'LinkedIn',
      'https://www.linkedin.com/in/vlixl',
      Icons.work_outline_rounded,
      Palette.sky,
    ),
    SocialLink(
      'Instagram',
      'https://www.instagram.com/vlixl.tech',
      Icons.camera_alt_outlined,
      Palette.orange,
    ),
  ];

  /// Computer science and machine learning work. Projects without a [url]
  /// show as "soon".
  // TODO(vlixl): replace the two placeholder slots with real projects.
  static const projects = <Project>[
    Project(
      title: 'vlixl.com',
      text:
          'This site: a portfolio built from scratch in Flutter, with its own '
          'music player.',
      icon: Icons.web_rounded,
      color: Palette.blue,
      tags: ['Flutter', 'Dart'],
      url: 'https://github.com/vlixl/vlixl.com',
    ),
    Project(
      title: 'Machine learning',
      text:
          "Models and experiments, with write-ups on what worked and what "
          "didn't.",
      icon: Icons.hub_outlined,
      color: Palette.violet,
      tags: ['ML'],
    ),
    Project(
      title: 'Research',
      text: 'Papers, notes and ideas on the way to becoming an ML scientist.',
      icon: Icons.science_outlined,
      color: Palette.orange,
      tags: ['Research'],
    ),
  ];
}
