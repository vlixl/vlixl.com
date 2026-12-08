import 'package:flutter/services.dart';

/// Folder the literary works live in. Every `.md` file in it shows up on the
/// writing page.
const writingFolder = 'assets/poems/';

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

  /// The first line of text, without formatting marks, for previews.
  String get opening {
    final line = body
        .split('\n')
        .map((l) => l.trim())
        .firstWhere((l) => l.isNotEmpty && l != '---', orElse: () => '');
    return line.replaceAll('*', '');
  }

  /// The first paragraph or stanza, without formatting marks, for previews.
  String get preview => body
      .split(RegExp(r'\n\s*\n'))
      .firstWhere((b) => b.trim() != '---', orElse: () => '')
      .split('\n')
      .map((l) => l.trim())
      .join('\n')
      .replaceAll('*', '');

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
      slug: _slug(file.replaceAll('.md', '')),
      body: body.trim(),
      date: DateTime.tryParse(header['date'] ?? ''),
      kind: header['kind'],
      note: header['note'],
    );
  }

  static String _slug(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r"['’]"), '')
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');
}

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', //
  'August', 'September', 'October', 'November', 'December',
];

/// "16 November 2026".
String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';
