import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../theme/theme.dart';
import 'track_cover.dart';

/// Large cover with a hard-edged color block behind it. With [onTap] it's
/// clickable.
class BigCover extends StatelessWidget {
  const BigCover({super.key, required this.release, this.onTap});
  final Release release;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cover = AspectRatio(
      aspectRatio: 1,
      child: Stack(
        children: [
          Positioned.fill(
            left: 16,
            top: 16,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: release.color,
                shape: bevel(40),
              ),
            ),
          ),
          Positioned.fill(
            right: 16,
            bottom: 16,
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: bevel(40)),
              child: TrackCover(release: release),
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return cover;
    return Semantics(
      link: true,
      label: '${release.title}, song page',
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(onTap: onTap, child: cover),
      ),
    );
  }
}
