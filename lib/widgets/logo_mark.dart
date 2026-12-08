import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';

/// One polygon of the vlixl mark, in the logo's own 1888.853 unit space.
class _Shard {
  const _Shard(this.color, this.points, this.from);
  final Color color;
  final List<Offset> points;

  /// Direction the shard flies in from during the assemble animation.
  final Offset from;
}

const double _unit = 1888.853;

const _shards = <_Shard>[
  _Shard(Palette.sky, [
    Offset(0, 276.616),
    Offset(0, 0),
    Offset(472.213, 0),
    Offset(472.213, 748.831),
  ], Offset(-1, -1)),
  _Shard(Palette.yellow, [
    Offset(1416.64, 0),
    Offset(1888.853, 0),
    Offset(1888.853, 276.616),
    Offset(1416.64, 748.831),
  ], Offset(1, -1)),
  _Shard(Palette.blue, [
    Offset(472.213, 1888.853),
    Offset(0, 1888.853),
    Offset(0, 1278.333),
    Offset(472.213, 1750.543),
  ], Offset(-1, 1)),
  _Shard(Palette.amber, [
    Offset(1888.853, 1278.333),
    Offset(1888.853, 1888.853),
    Offset(1416.64, 1888.853),
    Offset(1416.64, 1750.543),
  ], Offset(1, 1)),
  _Shard(Palette.pink, [
    Offset(0.002, 944.428),
    Offset(0.001, 276.616),
    Offset(944.428, 1221.043),
    Offset(777.475, 1387.995),
    Offset(944.428, 1554.949),
    Offset(777.475, 1721.902),
  ], Offset(-1.3, 0)),
  _Shard(Palette.orange, [
    Offset(944.426, 1554.95),
    Offset(777.473, 1387.997),
    Offset(1888.852, 276.617),
    Offset(1888.852, 944.429),
    Offset(944.425, 1888.855),
    Offset(777.473, 1721.903),
  ], Offset(1.3, 0)),
  _Shard(Palette.violet, [
    Offset(944.427, 667.812),
    Offset(610.521, 333.904),
    Offset(944.427, 0),
  ], Offset(0, -1.4)),
  _Shard(Palette.pink, [
    Offset(944.426, 0),
    Offset(1278.333, 333.904),
    Offset(944.426, 667.812),
  ], Offset(0, -1.4)),
];

/// The vlixl mark drawn from vectors so every shard can move on its own.
///
/// [assemble] 0 → shards scattered, 1 → logo complete (used by the splash).
class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 48, this.assemble = 1});

  final double size;
  final double assemble;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _LogoPainter(assemble));
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / _unit;
    for (var i = 0; i < _shards.length; i++) {
      final shard = _shards[i];
      // Staggered per-shard progress.
      final start = i * 0.07;
      final local = ((t - start) / (1 - start * 1.0)).clamp(0.0, 1.0);
      final eased = Curves.easeOutBack.transform(local);
      if (local <= 0) continue;

      final dist = (1 - eased) * size.width * 0.6;
      final offset = shard.from * dist;

      final path = Path();
      for (var j = 0; j < shard.points.length; j++) {
        final p = shard.points[j] * s + offset;
        j == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      path.close();

      final paint = Paint()
        ..color = shard.color.withValues(alpha: math.min(1, local * 2))
        ..isAntiAlias = true;
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.t != t;
}
