import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';
import 'layout.dart';
import 'reveal.dart';

/// A full-screen photo that opens a page, darkened on the left so the
/// [header] over it stays readable. A taller header grows the banner.
class PhotoBanner extends StatelessWidget {
  const PhotoBanner({
    super.key,
    required this.photo,
    required this.semanticLabel,
    required this.header,
    this.alignment = Alignment.center,
  });

  final String photo;
  final String semanticLabel;
  final Widget header;

  /// Which part of the photo stays in view when it's cropped.
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 900;
    final gutter = gutterFor(size.width);
    return Stack(
      children: [
        Positioned.fill(
          child: ColoredBox(
            color: Palette.ink,
            child: Image.asset(
              photo,
              fit: BoxFit.cover,
              alignment: alignment,
              semanticLabel: semanticLabel,
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: wide ? Alignment.centerLeft : Alignment.bottomCenter,
                end: wide ? Alignment.centerRight : Alignment.topCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.8),
                  Colors.black.withValues(alpha: 0.4),
                  Colors.black.withValues(alpha: 0.05),
                ],
                stops: const [0, 0.5, 1],
              ),
            ),
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: size.height),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: gutter,
              vertical: wide ? 120 : 72,
            ),
            child: ContentWidth(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Reveal(child: header),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
