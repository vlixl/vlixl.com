import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';

/// Giant washed-out chevrons and diamonds floating behind the page, like the
/// brand sheet. They drift at different speeds as the page scrolls.
class Backdrop extends StatelessWidget {
  const Backdrop({super.key, required this.scroll});
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: scroll,
      builder: (context, _) => CustomPaint(
        painter: _BackdropPainter(scroll.hasClients ? scroll.offset : 0),
        child: const SizedBox.expand(),
      ),
    ),
  );
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.offset);
  final double offset;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final u = (w > h ? w : h) * 0.5;

    // Big amber chevron, top-right (from the brand sheet).
    _poly(canvas, Palette.wash(Palette.amber, 0.3), [
      Offset(w - u * 0.55, -u * 0.05),
      Offset(w + u * 0.2, -u * 0.05),
      Offset(w + u * 0.2, u * 1.3),
      Offset(w - u * 0.75, u * 0.35),
    ], dy: -offset * 0.25);

    // Pink diamond, left.
    _diamond(
      canvas,
      Palette.wash(Palette.pink, 0.14),
      Offset(-u * 0.12, h * 0.75),
      u * 0.8,
      dy: -offset * 0.12,
    );

    // Sky diamond that appears lower down the page.
    _diamond(
      canvas,
      Palette.wash(Palette.sky, 0.1),
      Offset(w + u * 0.1, h * 1.5),
      u * 0.7,
      dy: -offset * 0.35,
    );

    // Violet triangle further down.
    _poly(canvas, Palette.wash(Palette.violet, 0.1), [
      Offset(-u * 0.2, h * 2.0),
      Offset(u * 0.7, h * 2.0 + u * 0.9),
      Offset(-u * 0.2, h * 2.0 + u * 1.8),
    ], dy: -offset * 0.45);
  }

  void _diamond(
    Canvas c,
    Color color,
    Offset center,
    double r, {
    double dy = 0,
  }) => _poly(c, color, [
    center + Offset(0, -r),
    center + Offset(r, 0),
    center + Offset(0, r),
    center + Offset(-r, 0),
  ], dy: dy);

  void _poly(Canvas c, Color color, List<Offset> pts, {double dy = 0}) {
    final p = Path()
      ..addPolygon([for (final o in pts) o + Offset(0, dy)], true);
    c.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => old.offset != offset;
}
