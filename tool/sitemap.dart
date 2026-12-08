// Writes web/sitemap.xml, the list of pages search engines should index.
//
// Run it after adding or renaming a song or a piece of writing, before
// building:
//
//   dart run tool/sitemap.dart
//
// Each piece's address comes from its file name, using the same rule as
// the site (lib/data/slug.dart).

import 'dart:io';

import 'package:vlixl/data/slug.dart';

const site = 'https://vlixl.com';

void main() {
  final pages = ['/', '/music', '/writing'];

  // Songs: the titles in `_single('Title', …)` lines of content.dart.
  // Comment lines are skipped, so examples in them don't count.
  final content = File('lib/data/content.dart')
      .readAsLinesSync()
      .where((l) => !l.trimLeft().startsWith('//'))
      .join('\n');
  final singles = RegExp(r"""_single\(\s*(['"])(.*?)\1""");
  for (final m in singles.allMatches(content)) {
    pages.add('/music/${slugify(m.group(2)!)}');
  }

  final files =
      Directory('assets/writing')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.md'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  for (final f in files) {
    final name = f.uri.pathSegments.last.replaceAll('.md', '');
    pages.add('/writing/${slugify(Uri.decodeComponent(name))}');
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
