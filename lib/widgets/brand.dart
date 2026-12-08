import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';
import '../theme/theme.dart';

/// The 7-color strip from the bottom of the brand sheet.
class ColorBar extends StatelessWidget {
  const ColorBar({super.key, this.height = 10});
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Row(
      // Stretch so each childless ColoredBox fills the bar's height.
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final c in Palette.spectrum) Expanded(child: ColoredBox(color: c)),
      ],
    ),
  );
}

/// A square turned 45°: the small accent used before labels and menu items.
class Diamond extends StatelessWidget {
  const Diamond({super.key, required this.color, this.size = 9});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: 0.785398,
    child: SizedBox.square(
      dimension: size,
      child: ColoredBox(color: color),
    ),
  );
}

/// The vlixl wordmark with each letter in its spectrum color.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 28, this.withDomain = false});
  final double size;
  final bool withDomain;

  static const _letters = [
    ('v', Palette.blue),
    ('l', Palette.sky),
    ('i', Palette.violet),
    ('x', Palette.pink),
    ('l', Palette.orange),
  ];
  static const _domain = [
    ('.', Palette.amber),
    ('c', Palette.yellow),
    ('o', Palette.orange),
    ('m', Palette.pink),
  ];

  @override
  Widget build(BuildContext context) {
    final style = AppText.wordmark(size);
    return Text.rich(
      TextSpan(
        children: [
          for (final (ch, c) in [..._letters, if (withDomain) ..._domain])
            TextSpan(
              text: ch,
              style: style.copyWith(color: c),
            ),
        ],
      ),
    );
  }
}

/// Small uppercase label with a colored diamond in front.
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color = Palette.pink});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Diamond(color: color),
      const SizedBox(width: 12),
      Text(text.toUpperCase(), style: AppText.label(color: color)),
    ],
  );
}
