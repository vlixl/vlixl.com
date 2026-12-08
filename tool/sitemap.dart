// Writes web/sitemap.xml, the list of pages search engines should index.
//
// Run it after adding or renaming a piece of writing, before building:
//
//   dart run tool/sitemap.dart
//
// Each piece's address comes from its file name, the same way the site
// works it out (lib/data/writing.dart).

import 'dart:io';

const site = 'https://vlixl.com';

void main() {
  final pages = ['/', '/music', '/writing'];
  final files =
      Directory('assets/poems')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.md'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  for (final f in files) {
    final name = f.uri.pathSegments.last.replaceAll('.md', '');
    pages.add('/writing/${slug(Uri.decodeComponent(name))}');
  }

  final xml = StringBuffer()
    ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
    ..writeln('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">');
  for (final p in pages) {
    xml.writeln('  <url><loc>$site${p == '/' ? '/' : p}</loc></url>');
  }
  xml.writeln('</urlset>');
  File('web/sitemap.xml').writeAsStringSync(xml.toString());
  stdout.writeln('Wrote web/sitemap.xml with ${pages.length} pages.');
}

/// Must match `Writing._slug` in lib/data/writing.dart.
String slug(String s) => s
    .toLowerCase()
    .replaceAll(RegExp(r"['’]"), '')
    .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
    .replaceAll(RegExp(r'^-|-$'), '');
