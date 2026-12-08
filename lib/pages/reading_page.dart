import 'package:material_ui/material_ui.dart';

import '../data/writing.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import '../widgets/hover.dart';
import '../widgets/layout.dart';
import '../widgets/prose.dart';
import '../widgets/reveal.dart';
import 'page_shell.dart';

/// One piece of writing on its own page: plain paper, a serif and a narrow
/// column, with nothing else to distract from the text.
class ReadingPage extends StatelessWidget {
  const ReadingPage({super.key, required this.slug});

  /// Which piece, from the address `/writing/<slug>`.
  final String slug;

  /// Widest the text gets, for comfortable line lengths.
  static const _measure = 660.0;

  @override
  Widget build(BuildContext context) => PageShell(
    page: SitePage.reading,
    backdrop: false,
    build: (shell) => [
      Section(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _measure),
            child: FutureBuilder(
              future: Writing.all(),
              builder: (context, snap) {
                final works = snap.data;
                if (works == null) return const SizedBox(height: 400);
                final work = works.where((w) => w.slug == slug).firstOrNull;
                if (work == null) {
                  return _Missing(onBack: () => shell.open(Routes.writing));
                }
                return _Work(
                  work: work,
                  onBack: () => shell.open(Routes.writing),
                );
              },
            ),
          ),
        ),
      ),
    ],
  );
}

class _Work extends StatelessWidget {
  const _Work({required this.work, required this.onBack});
  final Writing work;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final meta = [
      work.kind ?? 'Writing',
      if (work.date != null) formatDate(work.date!),
      '${work.minutes} min read',
    ].join('  ·  ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _BackLink(onTap: onBack),
        const SizedBox(height: 56),
        Reveal(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                meta.toUpperCase(),
                style: AppText.label(color: Palette.inkSoft, size: 11),
              ),
              const SizedBox(height: 20),
              Text(
                work.title,
                style: AppText.serif(
                  w < 600 ? 40 : 56,
                  height: 1.1,
                ).copyWith(letterSpacing: -0.5),
              ),
              if (work.note != null) ...[
                const SizedBox(height: 16),
                Text(
                  work.note!,
                  style: AppText.serif(
                    20,
                    color: Palette.inkSoft,
                  ).copyWith(fontStyle: FontStyle.italic),
                ),
              ],
              const SizedBox(height: 36),
              Container(width: 40, height: 2, color: Palette.orange),
              const SizedBox(height: 40),
            ],
          ),
        ),
        Reveal(
          delay: const Duration(milliseconds: 150),
          child: SelectionArea(child: Prose(text: work.body)),
        ),
        const SizedBox(height: 72),
        _BackLink(onTap: onBack),
      ],
    );
  }
}

class _BackLink extends StatelessWidget {
  const _BackLink({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Hover(
    onTap: onTap,
    builder: (context, hover) {
      final color = hover ? Palette.orange : Palette.inkSoft;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSlide(
            duration: const Duration(milliseconds: 200),
            offset: Offset(hover ? -0.25 : 0, 0),
            child: Icon(Icons.arrow_back_rounded, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Text('ALL WRITING', style: AppText.label(color: color, size: 12)),
        ],
      );
    },
  );
}

class _Missing extends StatelessWidget {
  const _Missing({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _BackLink(onTap: onBack),
      const SizedBox(height: 48),
      Text("This piece isn't here.", style: AppText.display(48)),
    ],
  );
}
