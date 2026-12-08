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

  /// Height of the nav bar that sits over the top of the banner.
  static const _navHeight = 64.0;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final w = size.width;
    final wide = w >= 900;
    final gutter = gutterFor(w);
    // At least as tall as the screen below the nav bar, with the header
    // centered in it. A taller header grows the banner instead.
    return Stack(
      children: [
        Positioned.fill(
          child: ColoredBox(
            color: Palette.ink,
            child: Image.asset(
              Content.musicPhoto,
              fit: BoxFit.cover,
              alignment: const Alignment(0.3, 0),
              semanticLabel: 'A wooden upright piano behind leaves',
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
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
        ),
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: size.height - _navHeight),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: gutter,
              vertical: wide ? 120 : 72,
            ),
            child: const ContentWidth(
              child: Align(
                alignment: Alignment.centerLeft,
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
        ),
      ],
    );
  }
}
