import 'package:material_ui/material_ui.dart';

/// The vlixl spectrum, taken straight from the logo.
/// Ordered cool → warm, exactly like the color strip in the brand sheet.
abstract final class Palette {
  static const blue = Color(0xFF2F5CF2);
  static const sky = Color(0xFF1796F7);
  static const violet = Color(0xFFB546E4);
  static const pink = Color(0xFFFF538E);
  static const orange = Color(0xFFFF8C28);
  static const amber = Color(0xFFFFB31D);
  static const yellow = Color(0xFFFFCD00);

  static const spectrum = [blue, sky, violet, pink, orange, amber, yellow];

  static const ink = Color(0xFF141026);
  static const inkSoft = Color(0xFF5B5672);
  static const paper = Color(0xFFFFFFFF);
  static const paperTint = Color(0xFFF8F6FC);

  /// Washed-out tint like the large background shapes in the brand sheet.
  static Color wash(Color c, [double amount = 0.16]) =>
      Color.lerp(paper, c, amount)!;

  /// Pick a spectrum color by any index (wraps around).
  static Color at(int i) => spectrum[i % spectrum.length];
}
