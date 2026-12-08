import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../player/controls.dart';
import '../player/player_controller.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import '../widgets/track_cover.dart';
import '../widgets/hover.dart';
import '../widgets/layout.dart';
import '../widgets/reveal.dart';

/// Grid of all releases.
class DiscographySection extends StatelessWidget {
  const DiscographySection({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final cols = w >= 1100 ? 3 : (w >= 640 ? 2 : 1);

    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Reveal(
            child: SectionHeader(
              eyebrow: 'All tracks',
              title: 'Every release,\nits own color.',
              color: Palette.sky,
              intro: 'Tap any cover to listen.',
            ),
          ),
          const SizedBox(height: 56),
          GridWrap(
            columns: cols,
            gap: 32,
            runGap: 48,
            children: [
              for (final (i, r) in Content.releases.indexed)
                Reveal(
                  delay: Duration(milliseconds: 80 * (i % cols)),
                  child: _ReleaseCard(release: r),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReleaseCard extends StatelessWidget {
  const _ReleaseCard({required this.release});
  final Release release;

  @override
  Widget build(BuildContext context) {
    final r = release;
    final p = PlayerScope.of(context);
    final playing = p.isCurrent(r) && p.playing;

    return Hover(
      onTap: () => p.play(r),
      builder: (context, hover) {
        final active = hover || playing;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardCover(release: r, active: active, playing: playing),
            const SizedBox(height: 18),
            Row(
              children: [
                Container(width: 4, height: 38, color: r.color),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.title, style: AppText.heading(24)),
                      const SizedBox(height: 2),
                      Text(
                        _meta(r),
                        style: AppText.label(color: Palette.inkSoft, size: 11),
                      ),
                    ],
                  ),
                ),
                if (playing) const Equalizer(active: true, height: 18),
              ],
            ),
          ],
        );
      },
    );
  }

  static String _meta(Release r) {
    final n = r.tracks.length;
    return '${r.type.toUpperCase()} · ${r.year} · $n '
        '${n == 1 ? 'TRACK' : 'TRACKS'}';
  }
}

/// The cover square. When [active] (hovered or playing) it lifts with a
/// colored glow and shows a play button in the bottom-left corner.
class _CardCover extends StatelessWidget {
  const _CardCover({
    required this.release,
    required this.active,
    required this.playing,
  });
  final Release release;
  final bool active;
  final bool playing;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOutCubic,
    transform: Matrix4.translationValues(0, active ? -8 : 0, 0),
    decoration: ShapeDecoration(
      shape: bevel(28),
      shadows: [
        BoxShadow(
          color: release.color.withValues(alpha: active ? 0.45 : 0),
          blurRadius: 40,
          offset: const Offset(0, 18),
        ),
      ],
    ),
    child: AspectRatio(
      aspectRatio: 1,
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: bevel(28)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            TrackCover(release: release),
            Positioned(
              left: 16,
              bottom: 16,
              child: AnimatedOpacity(
                opacity: active ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: PlayButton(
                  playing: playing,
                  size: 52,
                  color: Palette.ink,
                  onTap: () => PlayerScope.read(context).play(release),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
