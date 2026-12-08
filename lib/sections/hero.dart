import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../player/player_controller.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import '../widgets/brand.dart';
import '../widgets/geo_button.dart';
import '../widgets/layout.dart';
import '../widgets/reveal.dart';

/// Landing screen: the piano photo fills the whole screen, with the intro text
/// laid over it.
class HeroSection extends StatelessWidget {
  const HeroSection({super.key, required this.onExplore});
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 900;
    final featured = Content.featured;
    final player = PlayerScope.of(context);
    final playingFeatured = player.isCurrent(featured) && player.playing;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Reveal(
          child: Eyebrow('Featured · ${featured.title}', color: Palette.amber),
        ),
        const SizedBox(height: 24),
        Reveal(
          delay: const Duration(milliseconds: 120),
          child: Wordmark(size: wide ? 168 : math.min(120, size.width * 0.28)),
        ),
        const SizedBox(height: 12),
        Reveal(
          delay: const Duration(milliseconds: 220),
          child: Text(
            Content.tagline,
            style: AppText.heading(wide ? 34 : 26, color: Colors.white),
          ),
        ),
        const SizedBox(height: 18),
        Reveal(
          delay: const Duration(milliseconds: 320),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Text(
              Content.heroIntro,
              style: AppText.body(
                18,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
          ),
        ),
        const SizedBox(height: 36),
        Reveal(
          delay: const Duration(milliseconds: 420),
          child: Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              GeoButton(
                label: playingFeatured ? 'Pause' : 'Listen now',
                icon: playingFeatured
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                color: Palette.blue,
                onTap: () => player.isCurrent(featured)
                    ? player.toggle()
                    : player.play(featured),
              ),
              GeoButton(
                label: 'Explore music',
                color: Palette.pink,
                outlined: true,
                onTap: onExplore,
              ),
            ],
          ),
        ),
      ],
    );

    final gutter = gutterFor(size.width);
    return SizedBox(
      height: math.max(640, size.height),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: Palette.ink,
            child: Image.asset(
              Content.heroPhoto,
              fit: BoxFit.cover,
              // Keep the keyboard in view as the screen narrows.
              alignment: const Alignment(0.3, 0),
              semanticLabel: 'A wooden upright piano behind leaves',
            ),
          ),
          // Darken the side the text sits on so it stays readable.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: wide
                  ? LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Colors.black.withValues(alpha: 0.75),
                        Colors.black.withValues(alpha: 0.35),
                        Colors.black.withValues(alpha: 0.05),
                      ],
                      stops: const [0, 0.5, 1],
                    )
                  : LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.85),
                        Colors.black.withValues(alpha: 0.45),
                        Colors.black.withValues(alpha: 0.2),
                      ],
                      stops: const [0, 0.55, 1],
                    ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              110, // clear the nav bar
              gutter,
              wide ? 0 : 56,
            ),
            child: ContentWidth(
              child: Align(
                alignment: wide ? Alignment.centerLeft : Alignment.bottomLeft,
                child: text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
