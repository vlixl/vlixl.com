import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';
import '../theme/theme.dart';
import 'brand.dart';

/// Widest the page content gets.
const maxContentWidth = 1200.0;

/// Side padding for a screen of width [w].
double gutterFor(double w) => w < 600 ? 20 : (w < 1000 ? 40 : 64);

/// Size of a section's big title on a screen of width [w].
double sectionTitleSize(double w) => w < 600 ? 48 : (w < 1000 ? 68 : 88);

/// Centers [child] and caps its width at [maxContentWidth].
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxContentWidth),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}

/// A page section: responsive side gutters, vertical spacing, capped width.
class Section extends StatelessWidget {
  const Section({super.key, required this.child, this.vertical = 120});
  final Widget child;
  final double vertical;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: gutterFor(w),
        vertical: w < 600 ? vertical * 0.6 : vertical,
      ),
      child: ContentWidth(child: child),
    );
  }
}

/// Section header: eyebrow, big title, optional intro text.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.color = Palette.pink,
    this.intro,
    this.onDark = false,
  });

  final String eyebrow;
  final String title;
  final Color color;
  final String? intro;

  /// White text, for headers laid over a photo or dark background.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow(eyebrow, color: color),
        const SizedBox(height: 18),
        Text(
          title,
          style: AppText.display(
            sectionTitleSize(w),
            color: onDark ? Colors.white : Palette.ink,
          ),
        ),
        if (intro != null) ...[
          const SizedBox(height: 18),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(
              intro!,
              style: AppText.body(
                17,
                color: onDark
                    ? Colors.white.withValues(alpha: 0.85)
                    : Palette.inkSoft,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Lays [children] out in [columns] equal-width columns.
class GridWrap extends StatelessWidget {
  const GridWrap({
    super.key,
    required this.columns,
    required this.children,
    this.gap = 24,
    this.runGap,
  });

  final int columns;
  final List<Widget> children;
  final double gap;
  final double? runGap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final itemW = (c.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: runGap ?? gap,
        children: [
          for (final child in children) SizedBox(width: itemW, child: child),
        ],
      );
    },
  );
}
