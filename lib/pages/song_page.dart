import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../player/player_controller.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import '../sections/song_hero.dart';
import '../widgets/arrow_link.dart';
import '../widgets/brand.dart';
import '../widgets/hover.dart';
import '../widgets/layout.dart';
import '../widgets/reveal.dart';
import '../widgets/track_cover.dart';
import 'page_shell.dart';

/// One song's page, `/music/<slug>`: its cover and player, a few words
/// about it, and the next songs to listen to.
class SongPage extends StatelessWidget {
  const SongPage({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) {
    final release = Content.releaseAt(slug);
    return PageShell(
      page: SitePage.song,
      // The page draws its own shapes, tinted in the song's colors.
      backdrop: false,
      build: (_) => release == null
          ? [_Missing(onBack: () => Routes.open(context, Routes.music))]
          : [
              Stack(
                children: [
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(painter: _Tint(release.colors)),
                    ),
                  ),
                  Column(
                    children: [
                      SongHero(
                        release: release,
                        onBack: () => Routes.open(context, Routes.music),
                        padding: const EdgeInsets.only(top: 120, bottom: 96),
                      ),
                      _About(release: release),
                    ],
                  ),
                ],
              ),
              _MoreMusic(
                after: release,
                onOpen: (r) => Routes.open(context, Routes.song(r.slug)),
                onAll: () => Routes.open(context, Routes.music),
              ),
            ],
    );
  }
}

/// "About this piece": the song's [Release.summary] and [Release.blurb],
/// or a note that they're still to come.
class _About extends StatelessWidget {
  const _About({required this.release});
  final Release release;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final r = release;
    return Section(
      vertical: 24,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 88),
        child: Reveal(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Diamond(color: r.colors.last, size: 10),
                    const SizedBox(width: 14),
                    Text(
                      'ABOUT THIS PIECE',
                      style: AppText.label(color: Palette.inkSoft),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  r.summary.isEmpty
                      ? 'Still finding the words for this one'
                      : r.summary,
                  style: AppText.display(w < 600 ? 34 : 56),
                ),
                const SizedBox(height: 20),
                Text(
                  r.blurb.isEmpty
                      ? "I haven't written about this piece yet. For now, "
                            'press play and let it speak for itself.'
                      : r.blurb,
                  style: AppText.body(18),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The next three songs in the list, wrapping round to the start.
class _MoreMusic extends StatelessWidget {
  const _MoreMusic({
    required this.after,
    required this.onOpen,
    required this.onAll,
  });
  final Release after;
  final ValueChanged<Release> onOpen;
  final VoidCallback onAll;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final all = Content.releases;
    final i = all.indexOf(after);
    final next = [for (var k = 1; k <= 3; k++) all[(i + k) % all.length]];
    return Section(
      vertical: 0,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Full width, so "All music" sits at the far right.
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 32,
                runSpacing: 16,
                children: [
                  const Reveal(
                    child: SectionHeader(
                      eyebrow: 'Keep listening',
                      title: 'More music',
                      color: Palette.sky,
                    ),
                  ),
                  ArrowLink(
                    label: 'All music',
                    color: Palette.ink,
                    hoverColor: Palette.pink,
                    onTap: onAll,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            GridWrap(
              columns: w >= 900 ? 3 : (w >= 600 ? 2 : 1),
              gap: 32,
              runGap: 40,
              children: [
                for (final (k, r) in next.indexed)
                  Reveal(
                    delay: Duration(milliseconds: 80 * k),
                    child: _SongCard(release: r, onTap: () => onOpen(r)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SongCard extends StatelessWidget {
  const _SongCard({required this.release, required this.onTap});
  final Release release;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = release;
    return Semantics(
      link: true,
      label: r.title,
      child: Hover(
        onTap: onTap,
        builder: (context, hover) => AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, hover ? -6 : 0, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: ClipPath(
                  clipper: ShapeBorderClipper(shape: bevel(28)),
                  child: TrackCover(release: r),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(width: 4, height: 40, color: r.color),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.title, style: AppText.heading(22)),
                        const SizedBox(height: 4),
                        Text(
                          '${r.type} · ${r.year} · '
                                  '${formatDuration(r.duration)}'
                              .toUpperCase(),
                          style: AppText.label(
                            color: Palette.inkSoft,
                            size: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedSlide(
                    duration: const Duration(milliseconds: 220),
                    offset: Offset(hover ? 0.3 : 0, 0),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: hover ? Palette.ink : Palette.inkSoft,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Missing extends StatelessWidget {
  const _Missing({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Section(
    child: Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ArrowLink(
            label: 'All music',
            back: true,
            color: Palette.inkSoft,
            hoverColor: Palette.pink,
            onTap: onBack,
          ),
          const SizedBox(height: 48),
          Text("This song isn't here.", style: AppText.display(48)),
        ],
      ),
    ),
  );
}

/// Two big pale shapes behind the top of the page, in the song's colors:
/// a chevron top right and a diamond on the left.
class _Tint extends CustomPainter {
  _Tint(this.colors);
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    canvas.drawPath(
      Path()
        ..moveTo(w - 760 + 0.34 * 760 + 220, -140)
        ..lineTo(w + 220, -140)
        ..lineTo(w + 220, 840)
        ..lineTo(w - 760 + 220, -140 + 0.46 * 980)
        ..close(),
      Paint()..color = Palette.wash(colors.first, 0.14),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-20, 640)
        ..lineTo(260, 920)
        ..lineTo(-20, 1200)
        ..lineTo(-300, 920)
        ..close(),
      Paint()..color = Palette.wash(colors.last, 0.12),
    );
  }

  @override
  bool shouldRepaint(_Tint old) => old.colors != colors;
}
