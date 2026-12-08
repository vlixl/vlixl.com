import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';
import '../theme/theme.dart';

/// Spectrum-colored equalizer bars. Animates while [active].
class Equalizer extends StatefulWidget {
  const Equalizer({
    super.key,
    required this.active,
    this.bars = 7,
    this.height = 18,
    this.barWidth = 3,
  });
  final bool active;
  final int bars;
  final double height;
  final double barWidth;

  @override
  State<Equalizer> createState() => _EqualizerState();
}

class _EqualizerState extends State<Equalizer>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );

  @override
  void initState() {
    super.initState();
    if (widget.active) _c.repeat();
  }

  @override
  void didUpdateWidget(Equalizer old) {
    super.didUpdateWidget(old);
    if (widget.active && !_c.isAnimating) _c.repeat();
    if (!widget.active && _c.isAnimating) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Bar height as a fraction of [Equalizer.height], between 0.25 and 1.
  double _level(int i) {
    if (!widget.active) return 0.25;
    final wave = math.sin(_c.value * math.pi * 2 * (2 + i % 3) + i * 1.7);
    return 0.25 + 0.75 * (0.5 + 0.5 * wave);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, _) => Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < widget.bars; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 1),
            width: widget.barWidth,
            height: widget.height * _level(i),
            color: Palette.at(i),
          ),
      ],
    ),
  );
}

/// Play/pause button: a beveled square in [color].
class PlayButton extends StatelessWidget {
  const PlayButton({
    super.key,
    required this.playing,
    required this.onTap,
    this.size = 56,
    this.color = Palette.blue,
  });
  final bool playing;
  final VoidCallback onTap;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: ShapeDecoration(color: color, shape: bevel(size * 0.25)),
        child: Icon(
          playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
          color: Colors.white,
          size: size * 0.5,
        ),
      ),
    ),
  );
}

/// Progress bar made of the spectrum: the played part shows the colors.
class SpectrumProgress extends StatelessWidget {
  const SpectrumProgress({
    super.key,
    required this.value,
    this.onSeek,
    this.height = 6,
  });
  final double value;
  final ValueChanged<double>? onSeek;
  final double height;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      void seek(Offset local) =>
          onSeek?.call((local.dx / c.maxWidth).clamp(0.0, 1.0));
      return MouseRegion(
        cursor: onSeek == null ? MouseCursor.defer : SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => seek(d.localPosition),
          onHorizontalDragUpdate: (d) => seek(d.localPosition),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SizedBox(
              height: height,
              child: Stack(
                children: [
                  Container(color: Palette.ink.withValues(alpha: 0.08)),
                  ClipRect(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      widthFactor: value,
                      child: Container(
                        width: c.maxWidth,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(colors: Palette.spectrum),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
