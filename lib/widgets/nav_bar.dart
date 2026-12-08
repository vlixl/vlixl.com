import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';
import '../theme/theme.dart';
import 'brand.dart';
import 'hover.dart';
import 'layout.dart';
import 'logo_mark.dart';

/// A link in the nav. Its [key] marks the section the link scrolls to, on
/// pages that have one.
class NavItem {
  NavItem(this.label, this.color);
  final String label;
  final Color color;
  final key = GlobalKey();
}

/// Top bar: logo on the left, page and section links on the right (a menu button on
/// narrow screens). White over the landing photo; once the page scrolls it
/// frosts over and the links turn dark.
class NavBar extends StatelessWidget {
  const NavBar({
    super.key,
    required this.scroll,
    required this.items,
    required this.onTap,
    required this.onLogo,
    this.light = false,
    this.current,
  });

  /// Label of the page being shown, which stays highlighted.
  final String? current;

  final ScrollController scroll;
  final List<NavItem> items;
  final ValueChanged<NavItem> onTap;
  final VoidCallback onLogo;

  /// For pages that open on a light background: the bar starts out frosted
  /// with dark links instead of white ones.
  final bool light;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final compact = w < 820;

    Widget links(Color fg) => Row(
      children: [
        Hover(
          onTap: onLogo,
          builder: (_, _) => const Row(
            children: [
              LogoMark(size: 34),
              SizedBox(width: 12),
              Wordmark(size: 26),
            ],
          ),
        ),
        const Spacer(),
        if (compact)
          IconButton(
            icon: Icon(Icons.menu_rounded, color: fg),
            onPressed: () => _openMenu(context),
          )
        else
          for (final item in items)
            _NavLink(
              item: item,
              color: fg,
              selected: item.label == current,
              onTap: () => onTap(item),
            ),
      ],
    );

    return AnimatedBuilder(
      animation: scroll,
      builder: (context, _) {
        final scrolled = light || (scroll.hasClients && scroll.offset > 40);
        // t goes 0 → 1 as the bar frosts over. Only the white's opacity
        // changes, so the fade never passes through gray, and the blur eases
        // in with it instead of popping on.
        return TweenAnimationBuilder<double>(
          tween: Tween(end: scrolled ? 1 : 0),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          builder: (context, t, _) {
            final bar = Container(
              color: Colors.white.withValues(alpha: 0.82 * t),
              padding: EdgeInsets.symmetric(
                horizontal: gutterFor(w),
                vertical: lerpDouble(24, 14, t)!,
              ),
              child: links(Color.lerp(Colors.white, Palette.ink, t)!),
            );
            if (t == 0) return bar;
            return ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16 * t, sigmaY: 16 * t),
                child: bar,
              ),
            );
          },
        );
      },
    );
  }

  void _openMenu(BuildContext context) => showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Menu',
    barrierColor: Palette.ink.withValues(alpha: 0.4),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (ctx, _, _) => _NavMenu(
      items: items,
      onTap: (item) {
        Navigator.pop(ctx);
        onTap(item);
      },
    ),
    transitionBuilder: (_, a, _, child) => SlideTransition(
      position: Tween(
        begin: const Offset(0.3, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
      child: FadeTransition(opacity: a, child: child),
    ),
  );
}

/// Slide-in menu panel for narrow screens.
class _NavMenu extends StatelessWidget {
  const _NavMenu({required this.items, required this.onTap});
  final List<NavItem> items;
  final ValueChanged<NavItem> onTap;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topRight,
    child: Material(
      color: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(24),
        width: 280,
        decoration: ShapeDecoration(color: Palette.paper, shape: bevel(24)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final item in items)
              InkWell(
                onTap: () => onTap(item),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Diamond(color: item.color, size: 10),
                      const SizedBox(width: 16),
                      Text(item.label, style: AppText.heading(26)),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            const ColorBar(height: 6),
          ],
        ),
      ),
    ),
  );
}

/// Uppercase link with a color underline that grows on hover.
class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.item,
    required this.color,
    required this.onTap,
    this.selected = false,
  });
  final NavItem item;

  /// Whether this is the page being shown: stays as if hovered.
  final bool selected;

  /// Text color when not hovered.
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Hover(
    onTap: onTap,
    builder: (context, hovered) {
      final hover = hovered || selected;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              item.label.toUpperCase(),
              style: AppText.label(color: hover ? item.color : color, size: 12),
            ),
            const SizedBox(height: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 3,
              width: hover ? 28 : 0,
              color: item.color,
            ),
          ],
        ),
      );
    },
  );
}
