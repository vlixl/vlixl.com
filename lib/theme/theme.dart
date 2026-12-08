import 'package:material_ui/material_ui.dart';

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

/// Typography. Plus Jakarta Sans for everything except the wordmark (Outfit
/// Medium) and the writing pages (Newsreader, a serif for reading). The
/// fonts are bundled in assets/fonts and listed in pubspec.yaml; only the
/// weights and styles used here are included.
abstract final class AppText {
  static const sans = 'Plus Jakarta Sans';

  static TextStyle display(double size, {Color color = Palette.ink}) =>
      TextStyle(
        fontFamily: sans,
        fontSize: size,
        fontWeight: FontWeight.w400,
        height: 1.05,
        letterSpacing: -size * 0.025,
        color: color,
      );

  static TextStyle heading(double size, {Color color = Palette.ink}) =>
      TextStyle(
        fontFamily: sans,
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
  }) => TextStyle(
    fontFamily: sans,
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
  }) => TextStyle(
    fontFamily: 'Newsreader',
    fontSize: size,
    fontWeight: weight,
    height: height,
    color: color,
  );

  /// The vlixl logotype.
  static TextStyle wordmark(double size) => TextStyle(
    fontFamily: 'Outfit',
    fontSize: size,
    fontWeight: FontWeight.w500, // Outfit Medium
    height: 1.05,
    letterSpacing: -size * 0.025,
  );

  static TextStyle label({Color color = Palette.ink, double size = 13}) =>
      TextStyle(
        fontFamily: sans,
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
    textTheme: base.textTheme.apply(fontFamily: AppText.sans),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
  );
}
