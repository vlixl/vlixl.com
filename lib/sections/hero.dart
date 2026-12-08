import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import '../widgets/brand.dart';
import '../widgets/geo_button.dart';
import '../widgets/layout.dart';
import '../widgets/reveal.dart';

/// Landing screen: introduces Valentin, with the portrait filling the right
/// side on wide screens and the whole screen on narrow ones.
class HeroSection extends StatelessWidget {
  const HeroSection({super.key, required this.onWork, required this.onMusic});

  /// How the portrait is cropped on wide screens. Raise the second number to
  /// move the face up in the frame.
  static const _wideAlignment = Alignment(0.2, 0.15);
  final VoidCallback onWork;
  final VoidCallback onMusic;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 900;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Reveal(child: Eyebrow("Hi, I'm ${Content.name}", color: Palette.amber)),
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
            style: AppText.heading(wide ? 40 : 28, color: Colors.white),
          ),
        ),
        const SizedBox(height: 18),
        Reveal(
          delay: const Duration(milliseconds: 320),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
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
                label: 'See my work',
                icon: Icons.arrow_downward_rounded,
                color: Palette.blue,
                onTap: onWork,
              ),
              GeoButton(
                label: 'Hear my music',
                color: Palette.pink,
                outlined: true,
                onTap: onMusic,
              ),
            ],
          ),
        ),
      ],
    );

    final photo = Image.asset(
      Content.heroPhoto,
      fit: BoxFit.cover,
      // Keep the face in view: it sits right of center, a little high.
      alignment: wide ? _wideAlignment : const Alignment(0.4, -0.6),
      semanticLabel: 'Portrait of ${Content.name}',
    );

    final gutter = gutterFor(size.width);
    return SizedBox(
      height: math.max(680, size.height),
      child: ColoredBox(
        color: Palette.ink,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (wide)
              Positioned(
                top: 0,
                bottom: 0,
                right: 0,
                width: size.width * 0.6,
                child: Stack(
                  children: [
                    Positioned.fill(child: photo),
                    const _NameTag(alignment: _wideAlignment),
                  ],
                ),
              )
            else
              // On phones the photo fills the top part, so the text below
              // doesn't cover the face.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: size.height * 0.6,
                child: photo,
              ),
            // Blend the photo into the dark side the text sits on.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: wide
                    ? LinearGradient(
                        colors: [
                          Palette.ink,
                          Palette.ink,
                          Palette.ink.withValues(alpha: 0.5),
                          Palette.ink.withValues(alpha: 0),
                        ],
                        stops: const [0, 0.4, 0.58, 0.8],
                      )
                    : LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Palette.ink,
                          Palette.ink,
                          Palette.ink.withValues(alpha: 0.5),
                          Palette.ink.withValues(alpha: 0),
                        ],
                        stops: const [0, 0.45, 0.6, 0.8],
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
      ),
    );
  }
}

/// A small name tag off to the lower right of the face in the portrait, with
/// a violet block behind it like the featured cover. Works out where the face
/// lands after the photo is cropped to fill its box.
class _NameTag extends StatelessWidget {
  const _NameTag({required this.alignment});
  final Alignment alignment;

  // The portrait's size in pixels, and where the tag's top-left corner goes
  // in it (0–1): below and to the right of the face.
  static const _photoSize = Size(1084, 1448);
  static const _anchor = Offset(0.68, 0.6);

  /// How far the violet block sticks out below and to the right.
  static const _shadow = 6.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      final scale = math.max(w / _photoSize.width, h / _photoSize.height);
      final iw = _photoSize.width * scale, ih = _photoSize.height * scale;
      final left = (w - iw) * (alignment.x + 1) / 2 + _anchor.dx * iw;
      final top = (h - ih) * (alignment.y + 1) / 2 + _anchor.dy * ih;
      return Stack(
        children: [
          Positioned(
            left: left,
            top: top,
            child: Reveal(
              delay: const Duration(milliseconds: 600),
              child: Stack(
                children: [
                  Positioned.fill(
                    left: _shadow,
                    top: _shadow,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: Palette.yellow,
                        shape: bevel(10),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      right: _shadow,
                      bottom: _shadow,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: ShapeDecoration(
                        gradient: const LinearGradient(
                          colors: [Palette.pink, Palette.orange],
                        ),
                        shape: bevel(10),
                      ),
                      child: Text(
                        Content.name,
                        style: AppText.heading(15, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
}
