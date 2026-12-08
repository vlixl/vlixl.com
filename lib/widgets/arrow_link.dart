import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'hover.dart';

/// Uppercase text link with an arrow that nudges along on hover: "ALL MUSIC
/// →", or "← ALL WRITING" with [back].
class ArrowLink extends StatelessWidget {
  const ArrowLink({
    super.key,
    required this.label,
    required this.onTap,
    required this.color,
    required this.hoverColor,
    this.back = false,
  });

  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color hoverColor;

  /// Arrow on the left, pointing back.
  final bool back;

  @override
  Widget build(BuildContext context) => Hover(
    onTap: onTap,
    builder: (context, hover) {
      final c = hover ? hoverColor : color;
      final arrow = AnimatedSlide(
        duration: const Duration(milliseconds: 200),
        offset: Offset(hover ? (back ? -0.25 : 0.3) : 0, 0),
        child: Icon(
          back ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
          size: 18,
          color: c,
        ),
      );
      final text = Text(
        label.toUpperCase(),
        style: AppText.label(color: c, size: 12),
      );
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: back
            ? [arrow, const SizedBox(width: 10), text]
            : [text, const SizedBox(width: 10), arrow],
      );
    },
  );
}
