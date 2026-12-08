import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';
import '../theme/theme.dart';
import 'hover.dart';

/// A beveled button filled with a spectrum color. The outlined variant fills
/// on hover.
class GeoButton extends StatelessWidget {
  const GeoButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color = Palette.blue,
    this.icon,
    this.outlined = false,
  });

  final String label;
  final VoidCallback onTap;
  final Color color;
  final IconData? icon;
  final bool outlined;

  @override
  Widget build(BuildContext context) => Hover(
    onTap: onTap,
    builder: (context, hover) {
      final filled = !outlined || hover;
      final fg = filled ? Colors.white : color;
      return AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        transform: Matrix4.translationValues(0, hover ? -3 : 0, 0),
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
        decoration: ShapeDecoration(
          color: filled
              ? (hover && !outlined
                    ? Color.lerp(color, Palette.ink, 0.15)
                    : color)
              // The same color at zero opacity, not Colors.transparent, so
              // filling in on hover doesn't fade through gray.
              : color.withValues(alpha: 0),
          shape: bevelOutlined(12, color),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 10),
            ],
            Text(label.toUpperCase(), style: AppText.label(color: fg)),
          ],
        ),
      );
    },
  );
}
