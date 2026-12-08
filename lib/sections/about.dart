import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import '../widgets/layout.dart';
import '../widgets/reveal.dart';

/// Who Valentin is: the bio, and a card for each side of the work.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;

    final text = Reveal(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            eyebrow: 'About',
            title: 'The person\nbehind vlixl',
            color: Palette.violet,
          ),
          const SizedBox(height: 28),
          for (final para in Content.bio) ...[
            Text(para, style: AppText.body(18)),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );

    final facets = Column(
      children: [
        for (final (i, f) in Content.facets.indexed) ...[
          if (i > 0) const SizedBox(height: 16),
          Reveal(
            delay: Duration(milliseconds: 150 + 100 * i),
            child: _FacetCard(facet: f),
          ),
        ],
      ],
    );

    return Section(
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: text),
                const SizedBox(width: 80),
                Expanded(child: facets),
              ],
            )
          : Column(children: [text, const SizedBox(height: 32), facets]),
    );
  }
}

class _FacetCard extends StatelessWidget {
  const _FacetCard({required this.facet});
  final Facet facet;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: ShapeDecoration(
      color: Palette.wash(facet.color, 0.12),
      shape: bevel(18),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: ShapeDecoration(color: facet.color, shape: bevel(12)),
          child: Icon(facet.icon, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(facet.title, style: AppText.heading(26)),
              const SizedBox(height: 4),
              Text(facet.text, style: AppText.body(15)),
            ],
          ),
        ),
      ],
    ),
  );
}
