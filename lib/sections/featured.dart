import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/content.dart';
import '../player/controls.dart';
import '../player/player_controller.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import '../widgets/brand.dart';
import '../widgets/geo_button.dart';
import '../widgets/track_cover.dart';
import '../widgets/hover.dart';
import '../widgets/layout.dart';
import '../widgets/reveal.dart';

/// The featured release, with its full tracklist.
class FeaturedSection extends StatelessWidget {
  const FeaturedSection({super.key});

  @override
  Widget build(BuildContext context) {
    final r = Content.featured;
    final p = PlayerScope.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 900;

    final cover = Reveal(
      child: _BigCover(release: r, playing: p.isCurrent(r) && p.playing),
    );

    final details = Reveal(
      delay: const Duration(milliseconds: 150),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow('Featured ${r.type} · ${r.year}', color: r.color),
          const SizedBox(height: 16),
          Text(r.title, style: AppText.display(wide ? 72 : 48)),
          if (r.blurb.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(r.blurb, style: AppText.body(17)),
          ],
          const SizedBox(height: 28),
          for (var i = 0; i < r.tracks.length; i++)
            _TrackRow(release: r, index: i),
          const SizedBox(height: 28),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final (i, e) in r.links.entries.indexed)
                GeoButton(
                  label: e.key,
                  color: Palette.at(i + 3),
                  outlined: true,
                  onTap: () => launchUrl(Uri.parse(e.value)),
                ),
            ],
          ),
        ],
      ),
    );

    return Section(
      child: wide
          ? Row(
              children: [
                Expanded(child: cover),
                const SizedBox(width: 72),
                Expanded(child: details),
              ],
            )
          : Column(children: [cover, const SizedBox(height: 40), details]),
    );
  }
}

/// Large cover with a hard-edged color block behind it.
class _BigCover extends StatelessWidget {
  const _BigCover({required this.release, required this.playing});
  final Release release;
  final bool playing;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: Stack(
      children: [
        Positioned.fill(
          left: 16,
          top: 16,
          child: DecoratedBox(
            decoration: ShapeDecoration(color: release.color, shape: bevel(40)),
          ),
        ),
        Positioned.fill(
          right: 16,
          bottom: 16,
          child: ClipPath(
            clipper: ShapeBorderClipper(shape: bevel(40)),
            child: TrackCover(release: release),
          ),
        ),
        Positioned(
          left: 24,
          bottom: 48,
          child: PlayButton(
            playing: playing,
            size: 72,
            color: Palette.ink,
            onTap: () => PlayerScope.read(context).play(release),
          ),
        ),
      ],
    ),
  );
}

class _TrackRow extends StatelessWidget {
  const _TrackRow({required this.release, required this.index});
  final Release release;
  final int index;

  @override
  Widget build(BuildContext context) {
    final p = PlayerScope.of(context);
    final t = release.tracks[index];
    final current = p.isCurrent(release, index);
    final color = Palette.at(index + 2);

    return Hover(
      onTap: () => p.play(release, index),
      builder: (context, hover) => AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: ShapeDecoration(
          color: current
              ? Palette.wash(color, 0.18)
              : (hover ? Palette.wash(color, 0.08) : Colors.transparent),
          shape: bevel(10),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 36,
              child: current
                  ? Equalizer(active: p.playing, height: 16, bars: 4)
                  : Text(
                      (index + 1).toString().padLeft(2, '0'),
                      style: AppText.label(color: color),
                    ),
            ),
            Expanded(child: Text(t.title, style: AppText.heading(18))),
            Text(
              formatDuration(t.duration),
              style: AppText.label(color: Palette.inkSoft, size: 12),
            ),
          ],
        ),
      ),
    );
  }
}
