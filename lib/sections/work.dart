import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/content.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import '../widgets/hover.dart';
import '../widgets/layout.dart';
import '../widgets/reveal.dart';

/// Computer science and machine learning projects.
class WorkSection extends StatelessWidget {
  const WorkSection({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Reveal(
            child: SectionHeader(
              eyebrow: 'Work',
              title: 'Things I build.',
              color: Palette.blue,
              intro:
                  'Computer science and machine learning projects. '
                  'More are on the way.',
            ),
          ),
          const SizedBox(height: 56),
          GridWrap(
            columns: w >= 1000 ? 3 : (w >= 640 ? 2 : 1),
            children: [
              for (final (i, project) in Content.projects.indexed)
                Reveal(
                  delay: Duration(milliseconds: 100 * i),
                  child: _ProjectCard(project: project),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Outlined card that floods with its color on hover. Opens the project's
/// link when it has one.
class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project});
  final Project project;

  @override
  Widget build(BuildContext context) => Hover(
    onTap: project.url == null
        ? null
        : () => launchUrl(Uri.parse(project.url!)),
    builder: (context, hover) {
      final fg = hover ? Colors.white : project.color;
      return AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 300,
        decoration: ShapeDecoration(
          color: hover ? project.color : Palette.paper,
          shape: bevelOutlined(26, project.color),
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
                      : Palette.wash(project.color, 0.3),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(project.icon, size: 34, color: fg),
                  const Spacer(),
                  Text(
                    project.title,
                    style: AppText.heading(
                      32,
                      color: hover ? Colors.white : Palette.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    project.text,
                    style: AppText.body(
                      15,
                      color: hover
                          ? Colors.white.withValues(alpha: 0.9)
                          : Palette.inkSoft,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    [
                      ...project.tags,
                      project.url == null ? 'Soon' : 'View ↗',
                    ].join('  ·  ').toUpperCase(),
                    style: AppText.label(color: fg, size: 11),
                  ),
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
