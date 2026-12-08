import 'package:material_ui/material_ui.dart';

import '../data/models.dart';

/// Placeholder cover art: the release's two-color gradient with a white
/// audio-wave mark in the middle. Shows [Release.coverAsset] instead once
/// real artwork is set.
class TrackCover extends StatelessWidget {
  const TrackCover({super.key, required this.release});
  final Release release;

  @override
  Widget build(BuildContext context) {
    final art = release.coverAsset;
    if (art != null) return Image.asset(art, fit: BoxFit.cover);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: release.colors,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, c) => Center(
          child: Icon(
            Icons.graphic_eq,
            size: c.maxWidth * 0.32,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
