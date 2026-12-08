import 'package:flutter/services.dart';

import 'slug.dart';

/// Folder the literary works live in. Every `.md` file in it shows up on the
/// writing page.
const writingFolder = 'assets/writing/';

/// One piece of writing: a poem, a story, an essay.
///
/// Files start with a header between two `---` lines:
///
/// ```
/// ---
/// title: The Great Rabbit
/// date: 2026-04-14
/// kind: Story            (optional: shown above the title)
/// note: For my father.   (optional: shown under the title)
/// ---
/// ```
///
/// After that comes the text itself. Every line break is kept, and a blank
/// line starts a new paragraph or stanza.
class Writing {
  const Writing({
    required this.title,
    required this.slug,
    required this.body,
    this.date,
    this.kind,
    this.note,
  });

  final String title;

  /// The piece's address on the site: `/writing/<slug>`.
  final String slug;
  final String body;
  final DateTime? date;
  final String? kind;
  final String? note;

  /// Rough minutes to read, at 200 words a minute.
  int get minutes {
    final words = body.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    return (words.length / 200).ceil().clamp(1, 999);
  }

  /// The first paragraph or stanza, without formatting marks, for previews.
  String get preview => body
      .split(RegExp(r'\n\s*\n'))
      .firstWhere((b) => b.trim() != '---', orElse: () => '')
      .split('\n')
      .map((l) => l.trim())
      .join('\n')
      .replaceAll('*', '');

  /// The facts line: kind, date and, with [minutes], reading time. For
  /// example "Poem · 21 November 2026 · 1 min read".
  String meta({bool date = true, bool minutes = false}) => [
    ?kind,
    if (date && this.date != null) formatDate(this.date!),
    if (minutes) '${this.minutes} min read',
  ].join(' · ');

  static Future<List<Writing>>? _all;

  /// Every piece, newest first. Loaded once and then reused.
  static Future<List<Writing>> all() => _all ??= _load();

  static Future<List<Writing>> _load() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final files = manifest.listAssets().where(
      (a) => a.startsWith(writingFolder) && a.endsWith('.md'),
    );
    final works = [
      for (final f in files) _parse(f, await rootBundle.loadString(f)),
    ];
    final far = DateTime(0);
    works.sort((a, b) => (b.date ?? far).compareTo(a.date ?? far));
    return works;
  }

  static Writing _parse(String path, String raw) {
    final text = raw.replaceAll('\r\n', '\n');
    final header = <String, String>{};
    var body = text;
    final match = RegExp(r'^---\n([\s\S]*?)\n---\n?').firstMatch(text);
    if (match != null) {
      for (final line in match.group(1)!.split('\n')) {
        final i = line.indexOf(':');
        if (i > 0) {
          header[line.substring(0, i).trim().toLowerCase()] = line
              .substring(i + 1)
              .trim();
        }
      }
      body = text.substring(match.end);
    }
    final file = Uri.decodeComponent(path.split('/').last);
    final title = header['title'] ?? file.replaceAll('.md', '');
    return Writing(
      title: title,
      slug: slugify(file.replaceAll('.md', '')),
      body: body.trim(),
      date: DateTime.tryParse(header['date'] ?? ''),
      kind: header['kind'],
      note: header['note'],
    );
  }
}

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', //
  'August', 'September', 'October', 'November', 'December',
];

/// "16 November 2026".
String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';
