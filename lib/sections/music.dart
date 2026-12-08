import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../theme/palette.dart';
import '../widgets/layout.dart';
import '../widgets/photo_banner.dart';
import 'discography.dart';
import 'featured.dart';

/// The music page's content: a photo banner, the featured track, then every
/// release.
class MusicSection extends StatelessWidget {
  const MusicSection({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    children: [_MusicBanner(), FeaturedSection(), DiscographySection()],
  );
}

/// The piano photo across the full screen, with the section header over it.
class _MusicBanner extends StatelessWidget {
  const _MusicBanner();

  @override
  Widget build(BuildContext context) => const PhotoBanner(
    photo: Content.musicPhoto,
    alignment: Alignment(0.3, 0),
    semanticLabel: 'A wooden upright piano behind leaves',
    header: SectionHeader(
      eyebrow: 'Music',
      title: 'Piano and\norchestra',
      color: Palette.amber,
      onDark: true,
      intro:
          'I write and record my own pieces, from solo piano to '
          'full orchestral scores. Press play on any of them.',
    ),
  );
}
