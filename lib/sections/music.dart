import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../theme/palette.dart';
import '../widgets/layout.dart';
import '../widgets/reveal.dart';
import 'discography.dart';
import 'featured.dart';

/// Everything about the music: a photo banner, the featured track, then every
/// release.
class MusicSection extends StatelessWidget {
  const MusicSection({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    children: [_MusicBanner(), FeaturedSection(), DiscographySection()],
  );
}

/// The piano photo across the full width, with the section header over it.
class _MusicBanner extends StatelessWidget {
  const _MusicBanner();

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 900;
    final gutter = gutterFor(w);
    return SizedBox(
      height: wide ? 520 : 460,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: Palette.ink,
            child: Image.asset(
              Content.musicPhoto,
              fit: BoxFit.cover,
              alignment: const Alignment(0.3, 0),
              semanticLabel: 'A wooden upright piano behind leaves',
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: wide ? Alignment.centerLeft : Alignment.bottomCenter,
                end: wide ? Alignment.centerRight : Alignment.topCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.8),
                  Colors.black.withValues(alpha: 0.4),
                  Colors.black.withValues(alpha: 0.05),
                ],
                stops: const [0, 0.5, 1],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(gutter, 48, gutter, 56),
            child: const ContentWidth(
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Reveal(
                  child: SectionHeader(
                    eyebrow: 'Music',
                    title: 'Piano and\norchestra.',
                    color: Palette.amber,
                    onDark: true,
                    intro:
                        'I write and record my own pieces, from solo piano to '
                        'full orchestral scores. Press play on any of them.',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
