import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/content.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import '../widgets/brand.dart';
import '../widgets/geo_button.dart';
import '../widgets/hover.dart';
import '../widgets/layout.dart';
import '../widgets/logo_mark.dart';
import '../widgets/reveal.dart';
import '../widgets/share.dart';

/// Dark closing section with contact and socials, then the footer strip.
class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return ColoredBox(
      color: Palette.ink,
      child: Column(
        children: [
          const ColorBar(height: 10),
          Section(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Reveal(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Eyebrow('Contact', color: Palette.yellow),
                      const SizedBox(height: 18),
                      Text(
                        "Let's make\nsomething colorful.",
                        style: AppText.display(
                          sectionTitleSize(w),
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        'Research, internships, collaborations, music commissions or just a hello.',
                        style: AppText.body(18, color: Colors.white70),
                      ),
                      const SizedBox(height: 32),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          GeoButton(
                            label: Content.email,
                            icon: Icons.arrow_outward_rounded,
                            color: Palette.pink,
                            onTap: () =>
                                launchUrl(Uri.parse('mailto:${Content.email}')),
                          ),
                          // For visitors without a mail app set up, where
                          // the button above does nothing.
                          CopyAction(
                            action: () => copyText(Content.email),
                            builder: (context, done, onTap) => GeoButton(
                              label: done ? 'Copied' : 'Copy',
                              icon: done
                                  ? Icons.check_rounded
                                  : Icons.content_copy_rounded,
                              color: Palette.pink,
                              outlined: true,
                              onTap: onTap,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 72),
                Reveal(
                  delay: const Duration(milliseconds: 150),
                  child: Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    children: [
                      for (final s in Content.socials) _SocialTile(link: s),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const _Footer(),
        ],
      ),
    );
  }
}

class _SocialTile extends StatelessWidget {
  const _SocialTile({required this.link});
  final SocialLink link;

  @override
  Widget build(BuildContext context) => Hover(
    onTap: () => launchUrl(Uri.parse(link.url)),
    builder: (context, hover) => AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(18),
      transform: Matrix4.translationValues(0, hover ? -4 : 0, 0),
      decoration: ShapeDecoration(
        color: hover ? link.color : Colors.white.withValues(alpha: 0.06),
        shape: bevel(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(link.icon, color: hover ? Colors.white : link.color, size: 22),
          const SizedBox(width: 12),
          Text(link.name, style: AppText.heading(16, color: Colors.white)),
          const SizedBox(width: 18),
          Icon(
            Icons.arrow_outward_rounded,
            size: 16,
            color: Colors.white.withValues(alpha: hover ? 1 : 0.3),
          ),
        ],
      ),
    ),
  );
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final gutter = gutterFor(MediaQuery.sizeOf(context).width);
    return Padding(
      padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 140),
      child: ContentWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 1, color: Colors.white12),
            const SizedBox(height: 28),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 24,
              runSpacing: 16,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LogoMark(size: 28),
                    SizedBox(width: 12),
                    Wordmark(size: 24, withDomain: true),
                  ],
                ),
                Text(
                  '© ${DateTime.now().year} ${Content.name} · vlixl. '
                  'All colors reserved.',
                  style: AppText.body(13, color: Colors.white38),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
