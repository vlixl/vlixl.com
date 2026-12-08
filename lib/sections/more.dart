import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../data/writing.dart';
import '../player/controls.dart';
import '../player/player_controller.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import '../widgets/brand.dart';
import '../widgets/hover.dart';
import '../widgets/layout.dart';
import '../widgets/reveal.dart';
import '../widgets/track_cover.dart';

/// A taste of the music and writing pages on the home page: the featured
/// track, ready to play, and the newest piece of writing.
class MoreSection extends StatelessWidget {
  const MoreSection({
    super.key,
    required this.onMusic,
    required this.onWriting,
    required this.onRead,
  });

  final VoidCallback onMusic;
  final VoidCallback onWriting;

  /// Opens one piece of writing, by its slug.
  final ValueChanged<String> onRead;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final music = _MusicCard(onMore: onMusic);
    final writing = _WritingCard(onMore: onWriting, onRead: onRead);
    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Reveal(
            child: SectionHeader(
              eyebrow: 'Also',
              title: 'Music and words',
              color: Palette.pink,
              intro: 'What I make when I step away from the code.',
            ),
          ),
          const SizedBox(height: 56),
          if (wide)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: Reveal(child: music)),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Reveal(
                      delay: const Duration(milliseconds: 120),
                      child: writing,
                    ),
                  ),
                ],
              ),
            )
          else ...[
            Reveal(child: music),
            const SizedBox(height: 24),
            Reveal(child: writing),
          ],
        ],
      ),
    );
  }
}

/// Dark card with the featured track's cover and a play button.
class _MusicCard extends StatelessWidget {
  const _MusicCard({required this.onMore});
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final r = Content.featured;
    final p = PlayerScope.of(context);
    final playing = p.isCurrent(r) && p.playing;
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: ShapeDecoration(color: Palette.ink, shape: bevel(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox.square(
                dimension: 112,
                child: ClipPath(
                  clipper: ShapeBorderClipper(shape: bevel(14)),
                  child: TrackCover(release: r),
                ),
              ),
              const Spacer(),
              PlayButton(
                playing: playing,
                size: 56,
                color: r.color,
                onTap: () => p.play(r),
              ),
            ],
          ),
          const SizedBox(height: 28),
          const Eyebrow('Featured track', color: Palette.amber),
          const SizedBox(height: 12),
          Text(r.title, style: AppText.heading(32, color: Colors.white)),
          const SizedBox(height: 6),
          Text(
            '${r.type} · ${r.year}',
            style: AppText.body(15, color: Colors.white60),
          ),
          const Spacer(),
          const SizedBox(height: 28),
          _ArrowLink(
            label: 'All music',
            color: Colors.white,
            hoverColor: Palette.pink,
            onTap: onMore,
          ),
        ],
      ),
    );
  }
}

/// Light card with the newest piece of writing and its opening lines.
class _WritingCard extends StatelessWidget {
  const _WritingCard({required this.onMore, required this.onRead});
  final VoidCallback onMore;
  final ValueChanged<String> onRead;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(32),
    decoration: ShapeDecoration(
      color: Palette.wash(Palette.orange, 0.1),
      shape: bevel(24),
    ),
    child: FutureBuilder(
      future: Writing.all(),
      builder: (context, snap) {
        final latest = snap.data?.firstOrNull;
        if (latest == null) return const SizedBox(height: 280);
        final meta = [
          ?latest.kind,
          if (latest.date != null) formatDate(latest.date!),
        ].join(' · ');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Eyebrow('Latest writing', color: Palette.orange),
            const SizedBox(height: 18),
            Hover(
              onTap: () => onRead(latest.slug),
              builder: (context, hover) => AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: AppText.heading(
                  32,
                  color: hover ? Palette.orange : Palette.ink,
                ),
                child: Text(latest.title),
              ),
            ),
            const SizedBox(height: 6),
            Text(meta, style: AppText.body(15)),
            const SizedBox(height: 20),
            Text(
              latest.preview,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: AppText.serif(18, color: Palette.inkSoft),
            ),
            const Spacer(),
            const SizedBox(height: 28),
            Wrap(
              spacing: 32,
              runSpacing: 12,
              children: [
                _ArrowLink(
                  label: 'Read it',
                  color: Palette.ink,
                  hoverColor: Palette.orange,
                  onTap: () => onRead(latest.slug),
                ),
                _ArrowLink(
                  label: 'All writing',
                  color: Palette.ink,
                  hoverColor: Palette.orange,
                  onTap: onMore,
                ),
              ],
            ),
          ],
        );
      },
    ),
  );
}

/// Uppercase text link with an arrow that nudges right on hover.
class _ArrowLink extends StatelessWidget {
  const _ArrowLink({
    required this.label,
    required this.color,
    required this.hoverColor,
    required this.onTap,
  });
  final String label;
  final Color color;
  final Color hoverColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Hover(
    onTap: onTap,
    builder: (context, hover) {
      final c = hover ? hoverColor : color;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label.toUpperCase(), style: AppText.label(color: c, size: 12)),
          const SizedBox(width: 10),
          AnimatedSlide(
            duration: const Duration(milliseconds: 200),
            offset: Offset(hover ? 0.3 : 0, 0),
            child: Icon(Icons.arrow_forward_rounded, size: 18, color: c),
          ),
        ],
      );
    },
  );
}
