import 'package:flutter/rendering.dart';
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
import '../widgets/share.dart';
import '../pages/routes.dart';

/// Grid of all releases.
class DiscographySection extends StatelessWidget {
  const DiscographySection({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final cols = w >= 1100 ? 3 : (w >= 640 ? 2 : 1);
    // On phones a list is easier to scan than one big cover per screen.
    final list = w < 640;

    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Reveal(
            child: SectionHeader(
              eyebrow: 'All tracks',
              title: 'Every release,\nits own color.',
              color: Palette.sky,
              intro: 'Open any song for its page, or press play to listen.',
            ),
          ),
          const SizedBox(height: 56),
          if (list)
            Column(
              children: [
                for (final (i, r) in Content.releases.indexed)
                  Reveal(
                    delay: Duration(milliseconds: 40 * i),
                    child: _ReleaseRow(release: r),
                  ),
              ],
            )
          else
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
    final playing = p.isPlaying(r);

    // The cover and title open the song's page; the play button that shows
    // on the cover plays it.
    return Hover(
      builder: (context, hover) {
        final active = hover || playing;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => Routes.open(context, Routes.song(r.slug)),
                child: _CardCover(release: r, active: active, playing: playing),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Container(width: 4, height: 38, color: r.color),
                const SizedBox(width: 14),
                Expanded(child: _TitleLink(release: r, size: 24)),
                if (playing) ...[
                  const Equalizer(active: true, height: 18),
                  const SizedBox(width: 8),
                ],
                ShareButton(
                  path: Routes.song(r.slug),
                  title: r.title,
                  hoverColor: Palette.ink,
                  label: false,
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  static String _meta(Release r) =>
      '${r.type} · ${r.year} · ${formatDuration(r.duration)}'.toUpperCase();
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
              // Without a mouse there's no hover, so always show it.
              child: ListenableBuilder(
                listenable: RendererBinding.instance.mouseTracker,
                builder: (context, child) => AnimatedOpacity(
                  opacity:
                      active ||
                          !RendererBinding
                              .instance
                              .mouseTracker
                              .mouseIsConnected
                      ? 1
                      : 0,
                  duration: const Duration(milliseconds: 200),
                  child: PlayButton(
                    playing: playing,
                    size: 52,
                    color: Palette.ink,
                    onTap: () => PlayerScope.read(context).play(release),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// One release as a compact row, for phones: small cover, title, and a play
/// button that's always there.
class _ReleaseRow extends StatelessWidget {
  const _ReleaseRow({required this.release});
  final Release release;

  @override
  Widget build(BuildContext context) {
    final r = release;
    final p = PlayerScope.of(context);
    final playing = p.isPlaying(r);
    // The row opens the song's page; the play button plays it.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Routes.open(context, Routes.song(r.slug)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: Palette.ink.withValues(alpha: 0.1)),
          ),
        ),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 64,
              child: ClipPath(
                clipper: ShapeBorderClipper(shape: bevel(10)),
                child: TrackCover(release: r),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.title,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.heading(
                      19,
                      color: playing ? r.color : Palette.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _ReleaseCard._meta(r),
                    style: AppText.label(color: Palette.inkSoft, size: 10),
                  ),
                ],
              ),
            ),
            if (playing) ...[
              const Equalizer(active: true, height: 16),
              const SizedBox(width: 12),
            ],
            ShareButton(
              path: Routes.song(r.slug),
              title: r.title,
              hoverColor: Palette.ink,
              label: false,
            ),
            const SizedBox(width: 8),
            PlayButton(
              playing: playing,
              size: 44,
              color: r.color,
              onTap: () => p.play(r),
            ),
          ],
        ),
      ),
    );
  }
}

/// A song's title (and meta line) that opens its page, with an arrow that
/// appears on hover.
class _TitleLink extends StatelessWidget {
  const _TitleLink({required this.release, required this.size});
  final Release release;
  final double size;

  @override
  Widget build(BuildContext context) {
    final r = release;
    return Semantics(
      link: true,
      label: '${r.title}, song page',
      excludeSemantics: true,
      child: Hover(
        onTap: () => Routes.open(context, Routes.song(r.slug)),
        builder: (context, hover) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(
                    r.title,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.heading(size),
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 180),
                  opacity: hover ? 1 : 0,
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                    color: Palette.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              _ReleaseCard._meta(r),
              style: AppText.label(color: Palette.inkSoft, size: 11),
            ),
          ],
        ),
      ),
    );
  }
}
