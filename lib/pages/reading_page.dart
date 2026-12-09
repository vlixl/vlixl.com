import 'package:material_ui/material_ui.dart';

import '../data/writing.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import '../widgets/arrow_link.dart';
import '../widgets/layout.dart';
import '../widgets/prose.dart';
import '../widgets/reveal.dart';
import '../widgets/share.dart';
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
    build: (_) => [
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
                  return _Missing(
                    onBack: () => Routes.open(context, Routes.writing),
                  );
                }
                return _Work(
                  work: work,
                  onBack: () => Routes.open(context, Routes.writing),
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
    final meta = work.meta(minutes: true);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _links(work, onBack),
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
        _links(work, onBack),
      ],
    );
  }
}

/// "All writing" on the left, "Share" on the right.
Widget _links(Writing work, VoidCallback onBack) => Row(
  children: [
    _back(onBack),
    const Spacer(),
    ShareButton(path: Routes.work(work.slug), title: work.title),
  ],
);

Widget _back(VoidCallback onTap) => ArrowLink(
  label: 'All writing',
  back: true,
  color: Palette.inkSoft,
  hoverColor: Palette.orange,
  onTap: onTap,
);

class _Missing extends StatelessWidget {
  const _Missing({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _back(onBack),
      const SizedBox(height: 48),
      Text("This piece isn't here.", style: AppText.display(48)),
    ],
  );
}
