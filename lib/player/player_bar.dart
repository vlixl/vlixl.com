import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import '../widgets/track_cover.dart';
import 'controls.dart';
import 'player_controller.dart';

/// Sticky mini-player at the bottom of the screen. Hidden until something
/// plays, and again after it's closed.
class PlayerBar extends StatefulWidget {
  const PlayerBar({super.key});

  @override
  State<PlayerBar> createState() => _PlayerBarState();
}

class _PlayerBarState extends State<PlayerBar> {
  /// The last release shown, kept so the bar still has content while it
  /// slides away after being closed.
  Release? _shown;

  @override
  Widget build(BuildContext context) {
    final r = PlayerScope.of(context).release;
    if (r != null) _shown = r;
    final shown = _shown;
    return IgnorePointer(
      ignoring: r == null,
      child: AnimatedSlide(
        offset: r == null ? const Offset(0, 1.2) : Offset.zero,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        child: shown == null
            ? const SizedBox(height: 88)
            : _Bar(release: shown, open: r != null),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.release, required this.open});
  final Release release;

  /// False while the bar slides away after being closed.
  final bool open;

  @override
  Widget build(BuildContext context) {
    final p = PlayerScope.of(context);
    final r = release;
    final narrow = MediaQuery.sizeOf(context).width < 700;
    const white = Colors.white;

    return Container(
      margin: EdgeInsets.all(narrow ? 10 : 20),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      constraints: const BoxConstraints(maxWidth: 900),
      decoration: ShapeDecoration(
        color: Palette.ink,
        shape: bevel(18),
        shadows: [
          BoxShadow(
            color: r.color.withValues(alpha: 0.35),
            blurRadius: 40,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 56,
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: bevel(10)),
              child: TrackCover(release: r),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: open ? _NowPlaying(release: r) : const SizedBox.shrink(),
          ),
          if (!narrow) ...[
            const SizedBox(width: 16),
            Text(
              '${formatDuration(p.position)} / ${formatDuration(p.duration)}',
              style: AppText.label(color: Colors.white54, size: 11),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: p.previous,
              icon: const Icon(Icons.skip_previous_rounded, color: white),
            ),
          ],
          const SizedBox(width: 4),
          PlayButton(
            playing: p.playing,
            onTap: p.toggle,
            size: 44,
            color: r.color,
          ),
          IconButton(
            onPressed: p.next,
            icon: const Icon(Icons.skip_next_rounded, color: white),
          ),
          IconButton(
            onPressed: p.close,
            tooltip: 'Close player',
            icon: const Icon(Icons.close_rounded, color: Colors.white54),
          ),
        ],
      ),
    );
  }
}

/// Track title, release line and the seekable progress bar.
class _NowPlaying extends StatelessWidget {
  const _NowPlaying({required this.release});
  final Release release;

  @override
  Widget build(BuildContext context) {
    final p = PlayerScope.of(context);
    final track = p.track!;
    final preview = track.audioUrl == null ? ' · preview' : '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                track.title,
                overflow: TextOverflow.ellipsis,
                style: AppText.heading(16, color: Colors.white),
              ),
            ),
            const SizedBox(width: 10),
            Equalizer(active: p.playing, height: 14, bars: 5),
          ],
        ),
        Text(
          '${release.title} · ${release.type}$preview',
          overflow: TextOverflow.ellipsis,
          style: AppText.body(12, color: Colors.white54),
        ),
        SpectrumProgress(value: p.progress, onSeek: p.seek, height: 4),
      ],
    );
  }
}
