import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/content.dart';
import '../pages/routes.dart';
import '../player/controls.dart';
import '../player/player_controller.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import '../widgets/arrow_link.dart';
import '../widgets/big_cover.dart';
import '../widgets/brand.dart';
import '../widgets/geo_button.dart';
import '../widgets/layout.dart';
import '../widgets/reveal.dart';
import '../widgets/share.dart';

/// A song, big: its cover on one side; title, player, Share and details
/// on the other. The top of each song's page, and the featured track on the
/// music page.
class SongHero extends StatelessWidget {
  const SongHero({
    super.key,
    required this.release,
    this.featured = false,
    this.onBack,
    this.padding = const EdgeInsets.symmetric(vertical: 120),
  });

  final Release release;

  /// On the music page: says "Featured", and the cover and a "Song page"
  /// link open the song's page.
  final bool featured;

  /// Shows "← All music" at the top when set.
  final VoidCallback? onBack;

  /// Space above and below.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 900;
    final r = release;
    void openPage() => Routes.open(context, Routes.song(r.slug));
    final cover = Reveal(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: BigCover(release: r, onTap: featured ? openPage : null),
      ),
    );
    final details = Reveal(
      delay: const Duration(milliseconds: 150),
      child: _Details(
        release: r,
        featured: featured,
        onBack: onBack,
        onOpenPage: featured ? openPage : null,
      ),
    );
    final gutter = gutterFor(w);
    return Padding(
      padding: EdgeInsets.fromLTRB(gutter, padding.top, gutter, padding.bottom),
      child: ContentWidth(
        child: wide
            ? Row(
                children: [
                  Expanded(child: cover),
                  const SizedBox(width: 72),
                  Expanded(child: details),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [cover, const SizedBox(height: 48), details],
              ),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({
    required this.release,
    required this.featured,
    this.onBack,
    this.onOpenPage,
  });
  final Release release;
  final bool featured;
  final VoidCallback? onBack;
  final VoidCallback? onOpenPage;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final r = release;
    final length = formatDuration(r.duration);
    final eyebrow = '${featured ? 'Featured ' : ''}${r.type} · ${r.year}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (onBack != null) ...[
          ArrowLink(
            label: 'All music',
            back: true,
            color: Palette.inkSoft,
            hoverColor: Palette.pink,
            onTap: onBack!,
          ),
          const SizedBox(height: 24),
        ],
        Row(
          children: [
            Diamond(color: r.color, size: 10),
            const SizedBox(width: 14),
            Text(
              eyebrow.toUpperCase(),
              style: AppText.label(color: Palette.inkSoft),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(r.title, style: AppText.display(wide ? 96 : 52)),
        const SizedBox(height: 20),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: Content.name, style: AppText.heading(20)),
              TextSpan(text: '  ·  $length', style: AppText.body(20)),
            ],
          ),
        ),
        const SizedBox(height: 28),
        _PlayerStrip(release: r),
        const SizedBox(height: 28),
        // The song's details on the left, Share (and on the music page, a
        // link to the song's page) on the right; they stack when narrow.
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 32,
            runSpacing: 24,
            children: [
              Wrap(
                spacing: 48,
                runSpacing: 16,
                children: [
                  _Fact('Released', '${r.year}'),
                  _Fact('Length', length),
                  if (r.instruments.isNotEmpty) _Fact('For', r.instruments),
                ],
              ),
              Wrap(
                spacing: 24,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  CopyAction(
                    action: () => shareOrCopy(
                      siteUrl(Routes.song(r.slug)),
                      title: r.title,
                    ),
                    builder: (context, done, onTap) => GeoButton(
                      label: done ? 'Link copied' : 'Share',
                      icon: done
                          ? Icons.check_rounded
                          : Icons.ios_share_rounded,
                      color: Palette.ink,
                      outlined: true,
                      onTap: onTap,
                    ),
                  ),
                  if (onOpenPage != null)
                    ArrowLink(
                      label: 'Song page',
                      color: Palette.ink,
                      hoverColor: Palette.pink,
                      onTap: onOpenPage!,
                    ),
                ],
              ),
            ],
          ),
        ),
        if (r.links.isNotEmpty) ...[
          const SizedBox(height: 28),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final (i, e) in r.links.entries.indexed)
                GeoButton(
                  label: e.key,
                  color: Palette.at(i + 3),
                  outlined: true,
                  onTap: () => launchUrl(Uri.parse(e.value)),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Play button and progress for this song. Follows the player while this
/// song is loaded in it, and can seek then.
class _PlayerStrip extends StatelessWidget {
  const _PlayerStrip({required this.release});
  final Release release;

  @override
  Widget build(BuildContext context) {
    final p = PlayerScope.of(context);
    final current = p.isCurrent(release);
    final time = AppText.label(color: Palette.inkSoft, size: 12);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: ShapeDecoration(
        color: release.color.withValues(alpha: 0.1),
        shape: bevel(10),
      ),
      child: Row(
        children: [
          PlayButton(
            playing: p.isPlaying(release),
            size: 48,
            color: Palette.ink,
            onTap: () => p.play(release),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      formatDuration(current ? p.position : Duration.zero),
                      style: time,
                    ),
                    Text(formatDuration(release.duration), style: time),
                  ],
                ),
                const SizedBox(height: 10),
                SpectrumProgress(
                  value: current ? p.progress : 0,
                  onSeek: current ? p.seek : null,
                  height: 4,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label.toUpperCase(),
        style: AppText.label(color: Palette.inkSoft, size: 11),
      ),
      const SizedBox(height: 6),
      Text(value, style: AppText.heading(17)),
    ],
  );
}
