import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../data/writing.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import '../widgets/hover.dart';
import '../widgets/layout.dart';
import '../widgets/photo_banner.dart';
import '../widgets/reveal.dart';
import '../widgets/share.dart';
import 'page_shell.dart';

/// Every piece of writing, newest first. Each one opens on its own page.
class WritingPage extends StatelessWidget {
  const WritingPage({super.key});

  @override
  Widget build(BuildContext context) => PageShell(
    page: SitePage.writing,
    darkTop: true,
    build: (shell) => [
      const PhotoBanner(
        photo: Content.writingPhoto,
        alignment: Alignment(0.2, 0),
        semanticLabel: 'The keys of an old typewriter in warm light',
        header: SectionHeader(
          eyebrow: 'Writing',
          title: 'Things I write',
          color: Palette.amber,
          onDark: true,
          intro: 'Poems, stories and reflections, in my own words.',
        ),
      ),
      Section(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FutureBuilder(
              future: Writing.all(),
              builder: (context, snap) {
                final works = snap.data;
                if (works == null) return const SizedBox(height: 200);
                return Column(
                  children: [
                    for (final (i, w) in works.indexed)
                      Reveal(
                        delay: Duration(milliseconds: 80 * i),
                        child: _WorkRow(
                          work: w,
                          color: _colors[i % _colors.length],
                          onTap: () =>
                              Navigator.pushNamed(context, Routes.work(w.slug)),
                        ),
                      ),
                    Container(
                      height: 1,
                      color: Palette.ink.withValues(alpha: 0.12),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    ],
  );
}

/// One piece in the list: date, title, its opening line and reading time.
class _WorkRow extends StatelessWidget {
  const _WorkRow({
    required this.work,
    required this.color,
    required this.onTap,
  });
  final Writing work;

  /// This piece's accent, for its hover and reading time.
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 800;
    final date = work.date == null ? '' : formatDate(work.date!);
    final meta = work.meta(date: false, minutes: true);

    return Hover(
      onTap: onTap,
      // Like the nav links: the title takes the accent color and an
      // underline grows beneath it. No background, so nothing shifts.
      builder: (context, hover) => Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: Palette.ink.withValues(alpha: 0.12)),
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 32),
        // Slides right on hover. Only the content moves, not the divider.
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.only(left: hover ? 20 : 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (wide)
                SizedBox(
                  width: 220,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      date.toUpperCase(),
                      style: AppText.label(color: Palette.inkSoft, size: 11),
                    ),
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!wide && date.isNotEmpty) ...[
                      Text(
                        date.toUpperCase(),
                        style: AppText.label(color: Palette.inkSoft, size: 11),
                      ),
                      const SizedBox(height: 10),
                    ],
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: AppText.heading(
                        wide ? 36 : 28,
                        color: hover ? color : Palette.ink,
                      ),
                      child: Text(work.title),
                    ),
                    const SizedBox(height: 8),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 3,
                      width: hover ? 48 : 0,
                      color: color,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      work.preview.split('\n').first,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(17),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      meta.toUpperCase(),
                      style: AppText.label(color: color, size: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: ShareButton(
                  path: Routes.work(work.slug),
                  title: work.title,
                  hoverColor: color,
                  label: false,
                ),
              ),
              const SizedBox(width: 16),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: AnimatedSlide(
                  duration: const Duration(milliseconds: 220),
                  offset: Offset(hover ? 0.3 : 0, 0),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: hover ? color : Palette.inkSoft,
                    size: 28,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Each piece gets its own accent, in turn. Yellow and amber are left out:
/// too light for text on white.
const _colors = [
  Palette.pink,
  Palette.violet,
  Palette.blue,
  Palette.orange,
  Palette.sky,
];
