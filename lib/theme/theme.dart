import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'palette.dart';

/// Sharp corners everywhere: a bevel cut instead of a rounded radius.
ShapeBorder bevel([double cut = 14]) => BeveledRectangleBorder(
  borderRadius: BorderRadius.only(
    topLeft: Radius.circular(cut),
    bottomRight: Radius.circular(cut),
  ),
);

/// [bevel] with a [color] outline of [width].
ShapeBorder bevelOutlined(double cut, Color color, [double width = 2]) =>
    (bevel(cut) as BeveledRectangleBorder).copyWith(
      side: BorderSide(color: color, width: width),
    );

/// Typography: plusJakartaSans (a refined geometric sans in the Futura tradition) for
/// display, headings and labels, used light with open spacing for elegance;
/// Inter for body text, for clean, effortless reading.
abstract final class AppText {
  static TextStyle display(double size, {Color color = Palette.ink}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: FontWeight.w400,
        height: 1.05,
        letterSpacing: -size * 0.025,
        color: color,
      );

  static TextStyle heading(double size, {Color color = Palette.ink}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: FontWeight.w500,
        height: 1.2,
        letterSpacing: -size * 0.01,
        color: color,
      );

  static TextStyle body(
    double size, {
    Color color = Palette.inkSoft,
    FontWeight weight = FontWeight.w400,
  }) => GoogleFonts.plusJakartaSans(
    fontSize: size * 0.94,
    fontWeight: weight,
    height: 1.75,
    color: color,
  );

  /// Serif for reading: the writing pages' titles and text.
  static TextStyle serif(
    double size, {
    Color color = Palette.ink,
    FontWeight weight = FontWeight.w400,
    double height = 1.7,
  }) => GoogleFonts.newsreader(
    fontSize: size,
    fontWeight: weight,
    height: height,
    color: color,
  );

  /// The vlixl logotype.
  static TextStyle wordmark(double size) => GoogleFonts.outfit(
    fontSize: size,
    fontWeight: FontWeight.w500, // Outfit Medium
    height: 1.05,
    letterSpacing: -size * 0.025,
  );

  static TextStyle label({Color color = Palette.ink, double size = 13}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: FontWeight.w500,
        letterSpacing: size * 0.28,
        color: color,
      );
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Palette.violet,
      primary: Palette.blue,
      secondary: Palette.pink,
      surface: Palette.paper,
    ),
    scaffoldBackgroundColor: Palette.paper,
  );
  return base.copyWith(
    textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
  );
}
