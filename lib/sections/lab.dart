import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import '../widgets/hover.dart';
import '../widgets/layout.dart';
import '../widgets/reveal.dart';

/// "Coming next": space reserved for future parts of the site.
class LabSection extends StatelessWidget {
  const LabSection({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Reveal(
            child: SectionHeader(
              eyebrow: 'Coming next',
              title: 'More shapes\non the way.',
              color: Palette.orange,
              intro:
                  'The music is the center — but vlixl keeps growing. '
                  'Here is what is being built around it.',
            ),
          ),
          const SizedBox(height: 56),
          GridWrap(
            columns: w >= 1000 ? 3 : (w >= 640 ? 2 : 1),
            children: [
              for (final (i, idea) in Content.lab.indexed)
                Reveal(
                  delay: Duration(milliseconds: 100 * i),
                  child: _LabCard(idea: idea),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Outlined card that floods with its color on hover.
class _LabCard extends StatelessWidget {
  const _LabCard({required this.idea});
  final LabIdea idea;

  @override
  Widget build(BuildContext context) => Hover(
    builder: (context, hover) {
      final fg = hover ? Colors.white : idea.color;
      return AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 260,
        decoration: ShapeDecoration(
          color: hover ? idea.color : Palette.paper,
          shape: bevelOutlined(26, idea.color),
        ),
        child: Stack(
          children: [
            // Corner triangle that grows on hover.
            Positioned(
              right: 0,
              top: 0,
              child: ClipPath(
                clipper: const _CornerClipper(),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: hover ? 120 : 70,
                  height: hover ? 120 : 70,
                  color: hover
                      ? Colors.white.withValues(alpha: 0.25)
                      : Palette.wash(idea.color, 0.3),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(idea.icon, size: 34, color: fg),
                  const Spacer(),
                  Text(
                    idea.title,
                    style: AppText.heading(
                      28,
                      color: hover ? Colors.white : Palette.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    idea.text,
                    style: AppText.body(
                      15,
                      color: hover
                          ? Colors.white.withValues(alpha: 0.9)
                          : Palette.inkSoft,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('SOON', style: AppText.label(color: fg, size: 11)),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _CornerClipper extends CustomClipper<Path> {
  const _CornerClipper();

  @override
  Path getClip(Size s) => Path()
    ..moveTo(0, 0)
    ..lineTo(s.width, 0)
    ..lineTo(s.width, s.height)
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => true;
}
