import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';
import '../theme/theme.dart';

/// Lays out a piece of writing exactly as it was typed: every line break is
/// kept, blank lines separate paragraphs and stanzas, and a line of just
/// `---` becomes a divider. `*italic*`, `**bold**` and `***both***` work
/// inside the text. Set in the reading serif.
class Prose extends StatelessWidget {
  const Prose({super.key, required this.text, this.accent = Palette.orange});

  final String text;

  /// Color of the dividers.
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final style = AppText.serif(w < 600 ? 19 : 21, height: 1.75);
    final blocks = text.trim().split(RegExp(r'\n\s*\n'));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, block) in blocks.indexed) ...[
          if (i > 0) const SizedBox(height: 26),
          if (RegExp(r'^\s*(-{3,}|\*{3,}|_{3,})\s*$').hasMatch(block))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: Container(width: 40, height: 2, color: accent),
              ),
            )
          else
            Text.rich(
              TextSpan(
                children: _inline(
                  block.split('\n').map((l) => l.trimRight()).join('\n'),
                ),
              ),
              style: style,
            ),
        ],
      ],
    );
  }

  static final _marks = RegExp(
    r'\*\*\*(.+?)\*\*\*|\*\*(.+?)\*\*|\*(.+?)\*',
    dotAll: true,
  );

  /// Splits [s] into plain, italic and bold runs.
  static List<InlineSpan> _inline(String s) {
    final spans = <InlineSpan>[];
    var at = 0;
    for (final m in _marks.allMatches(s)) {
      if (m.start > at) spans.add(TextSpan(text: s.substring(at, m.start)));
      final (text, bold, italic) = m.group(1) != null
          ? (m.group(1)!, true, true)
          : m.group(2) != null
          ? (m.group(2)!, true, false)
          : (m.group(3)!, false, true);
      spans.add(
        TextSpan(
          text: text,
          style: TextStyle(
            fontWeight: bold ? FontWeight.w700 : null,
            fontStyle: italic ? FontStyle.italic : null,
          ),
        ),
      );
      at = m.end;
    }
    if (at < s.length) spans.add(TextSpan(text: s.substring(at)));
    return spans;
  }
}
