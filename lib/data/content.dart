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
  static const tagline = 'Code, research and music.';

  /// Full-screen photo on the landing screen.
  static const heroPhoto = 'assets/images/portrait.webp';

  /// Wide photo that opens the music section.
  static const musicPhoto = 'assets/images/piano.webp';

  // TODO(vlixl): edit these in your own words.
  static const heroIntro =
      "I'm a computer science student working toward becoming a machine "
      'learning scientist. vlixl is the name I put on everything I make: '
      'software, research, and music for piano and orchestra.';

  static const bio = [
    "I'm Valentin Avren, a computer science student working toward a career "
        'as a machine learning scientist.',
    'I also compose for piano and orchestra. Code and composition are closer '
        'than they look: both are about finding structure and shaping it into '
        'something that works.',
    "vlixl is the name I put on all of it, and it'll grow as I do.",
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
  ];

  static const email = 'hello@vlixl.com'; // TODO(vlixl): real contact address

  // Newest first. TODO(vlixl): order and years were guessed from the file
  // dates; fix them if they're off, and group tracks into EPs/albums if any
  // belong together.
  static final releases = <Release>[
    _single('Dear Valentin', 2026, [Palette.pink, Palette.orange], 200),
    _single('Echo', 2026, [_teal, Palette.sky], 212),
    _single('The Last Listener', 2026, [_green, Palette.yellow], 168),
    _single('Arunika', 2026, [Palette.orange, Palette.amber], 216),
    _single('Eternal Twilight', 2026, [Palette.blue, Palette.violet], 178),
    _single('Revived by the Light', 2026, [Palette.violet, Palette.pink], 205),
    _single('Reverie', 2025, [Palette.amber, Palette.yellow], 185),
    _single("Dawn's Ode", 2026, [Palette.sky, Palette.pink], 95),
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
  static Release _single(
    String title,
    int year,
    List<Color> colors,
    int seconds,
  ) => Release(
    title: title,
    type: 'Single',
    year: year,
    colors: colors,
    tracks: [
      Track(
        title: title,
        duration: Duration(seconds: seconds),
        audioUrl: 'assets/music/$title.mp3',
      ),
    ],
  );

  // TODO(vlixl): real profile URLs (only GitHub is real so far).
  static const socials = <SocialLink>[
    SocialLink(
      'GitHub',
      'https://github.com/vlixl',
      Icons.code_rounded,
      Palette.blue,
    ),
    SocialLink(
      'LinkedIn',
      'https://linkedin.com',
      Icons.work_outline_rounded,
      Palette.sky,
    ),
    SocialLink(
      'Spotify',
      'https://open.spotify.com',
      Icons.graphic_eq,
      Palette.violet,
    ),
    SocialLink(
      'YouTube',
      'https://youtube.com',
      Icons.play_arrow_rounded,
      Palette.pink,
    ),
    SocialLink(
      'Instagram',
      'https://instagram.com',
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
