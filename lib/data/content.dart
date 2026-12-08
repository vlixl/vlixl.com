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
  static const artist = 'vlixl';
  static const name = 'Valentin Avren';
  static const tagline = 'Music in full color.';

  /// Full-screen photo on the landing screen.
  static const heroPhoto = 'assets/images/hero.webp';

  /// Photo for the about section (WebP: small file, works on every platform).
  static const portrait = 'assets/images/portrait.webp';

  static const heroIntro =
      'Composer writing for piano and orchestra: quiet, intimate keys and '
      'wide, cinematic strings, every piece in its own color.';

  static const bio = [
    'vlixl is the music project of Valentin Avren, a composer writing for '
        'solo piano and full orchestra. Each piece starts small, a single '
        'melody or a few chords at the keys, and grows into something with '
        'its own color.',
    'Rooted in classical and film music, the work moves between quiet, '
        'intimate piano pieces and sweeping orchestral scores made for '
        'close listening.',
  ];

  static const stats = [('7', 'colors'), ('∞', 'angles'), ('1', 'sound')];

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
  ];

  /// The track you're proudest of: shown on the landing screen and at the
  /// top of the music section, and what "Listen now" plays.
  static Release get featured =>
      releases.firstWhere((r) => r.title == 'Revived by the Light');

  /// A fresh green next to yellow on the color wheel, for The Last Listener.
  static const _green = Color(0xFF3DBE5A);

  /// A teal next to sky on the color wheel, so Echo gets its own gradient.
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

  // TODO(vlixl): real profile URLs.
  static const socials = <SocialLink>[
    SocialLink(
      'Spotify',
      'https://open.spotify.com',
      Icons.graphic_eq,
      Palette.blue,
    ),
    SocialLink(
      'SoundCloud',
      'https://soundcloud.com',
      Icons.cloud_outlined,
      Palette.orange,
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
      Palette.violet,
    ),
    SocialLink(
      'Bandcamp',
      'https://bandcamp.com',
      Icons.album_outlined,
      Palette.sky,
    ),
  ];

  /// The "other ideas" — spaces reserved on the site for what comes next.
  static const lab = <LabIdea>[
    LabIdea(
      'Visuals',
      'Generative artwork and videos made in the same '
          'geometric language as the music.',
      Icons.auto_awesome_mosaic_outlined,
      Palette.sky,
    ),
    LabIdea(
      'Live',
      'Concerts, recitals and streams — dates will land here.',
      Icons.podcasts,
      Palette.pink,
    ),
    LabIdea(
      'Store',
      'Merch, prints and physical releases.',
      Icons.shopping_bag_outlined,
      Palette.amber,
    ),
  ];
}
