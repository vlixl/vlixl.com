import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import 'song_hero.dart';

/// The featured song on the music page: the same big view as the top of
/// its own page, plus a link to that page.
class FeaturedSection extends StatelessWidget {
  const FeaturedSection({super.key});

  @override
  Widget build(BuildContext context) =>
      SongHero(release: Content.featured, featured: true);
}
