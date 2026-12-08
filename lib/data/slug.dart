/// Turns a piece's file name into its address: "The Great Rabbit" →
/// "the-great-rabbit".
///
/// Plain Dart with no Flutter imports, so `tool/sitemap.dart` can use the
/// exact same rule.
String slugify(String name) => name
    .toLowerCase()
    .replaceAll(RegExp(r"['’]"), '')
    .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
    .replaceAll(RegExp(r'^-|-$'), '');
