import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import '../widgets/brand.dart';
import '../widgets/layout.dart';
import '../widgets/reveal.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;

    final art = const Reveal(child: _Portrait());

    final text = Reveal(
      delay: const Duration(milliseconds: 150),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            eyebrow: 'About',
            title: 'Sound with\nsharp edges.',
            color: Palette.violet,
          ),
          const SizedBox(height: 28),
          for (final para in Content.bio) ...[
            Text(para, style: AppText.body(18)),
            const SizedBox(height: 16),
          ],
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              for (final (i, (n, label)) in Content.stats.indexed)
                Container(
                  width: 132,
                  padding: const EdgeInsets.all(20),
                  decoration: ShapeDecoration(
                    color: Palette.wash(Palette.at(i * 2 + 1), 0.14),
                    shape: bevel(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n,
                        style: AppText.display(
                          44,
                          color: Palette.at(i * 2 + 1),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(label.toUpperCase(), style: AppText.label(size: 11)),
                    ],
                  ),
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
                Expanded(child: art),
                const SizedBox(width: 80),
                Expanded(child: text),
              ],
            )
          : Column(children: [art, const SizedBox(height: 48), text]),
    );
  }
}

/// The artist photo in a beveled frame, with color shards around it and a
/// name tag in the corner. The photo is set by [Content.portrait].
class _Portrait extends StatelessWidget {
  const _Portrait();

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return AspectRatio(
      aspectRatio: 0.85,
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth, h = c.maxHeight;
          // Decode the photo at the size it is shown, not its full resolution.
          final decodeWidth = (w * 0.88 * dpr).round().clamp(1, 1084);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              // Color shards around the frame.
              Positioned(
                left: -w * 0.06,
                top: -w * 0.06,
                child: _tri(w * 0.38, Palette.sky, 0),
              ),
              Positioned(
                right: -w * 0.06,
                bottom: -w * 0.06,
                child: _tri(w * 0.42, Palette.orange, 2),
              ),
              Positioned(
                right: w * 0.08,
                top: -w * 0.08,
                child: Diamond(color: Palette.yellow, size: w * 0.12),
              ),
              Positioned.fill(
                left: w * 0.06,
                right: w * 0.06,
                top: h * 0.04,
                bottom: h * 0.04,
                child: ClipPath(
                  clipper: ShapeBorderClipper(shape: bevel(w * 0.18)),
                  child: ColoredBox(
                    color: Palette.ink,
                    child: Image.asset(
                      Content.portrait,
                      fit: BoxFit.cover,
                      // Keep the face in frame: it sits right of center.
                      alignment: const Alignment(0.25, -0.1),
                      cacheWidth: decodeWidth,
                      semanticLabel: 'Portrait of ${Content.name}',
                      frameBuilder: (context, child, frame, sync) =>
                          AnimatedOpacity(
                            opacity: sync || frame != null ? 1 : 0,
                            duration: const Duration(milliseconds: 500),
                            child: child,
                          ),
                    ),
                  ),
                ),
              ),
              // Name tag over the bottom-left corner of the photo.
              Positioned(left: 0, bottom: h * 0.1, child: const _NameTag()),
            ],
          );
        },
      ),
    );
  }

  Widget _tri(double s, Color c, int quarterTurns) => RotatedBox(
    quarterTurns: quarterTurns,
    child: ClipPath(
      clipper: _TriangleClipper(),
      child: Container(width: s, height: s, color: c),
    ),
  );
}

class _NameTag extends StatelessWidget {
  const _NameTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 24, 14),
      decoration: ShapeDecoration(color: Palette.paper, shape: bevel(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 4, height: 34, color: Palette.violet),
          const SizedBox(width: 14),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(Content.name, style: AppText.heading(20)),
              const SizedBox(height: 2),
              Text(
                'IS ${Content.artist.toUpperCase()}',
                style: AppText.label(color: Palette.violet, size: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()
    ..moveTo(0, 0)
    ..lineTo(s.width, 0)
    ..lineTo(0, s.height)
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
