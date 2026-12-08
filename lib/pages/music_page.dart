import 'package:material_ui/material_ui.dart';

import '../sections/contact.dart';
import '../sections/music.dart';
import '../theme/palette.dart';
import '../widgets/nav_bar.dart';
import 'page_shell.dart';

/// The music page: the piano banner, the featured track and every release,
/// with contact at the bottom like on the home page.
class MusicPage extends StatefulWidget {
  const MusicPage({super.key});

  static const route = '/music';

  @override
  State<MusicPage> createState() => _MusicPageState();
}

class _MusicPageState extends State<MusicPage> with SectionScroll {
  final _about = NavItem('About', Palette.violet);
  final _work = NavItem('Work', Palette.blue);
  final _music = NavItem('Music', Palette.pink);
  final _contact = NavItem('Contact', Palette.orange);

  void _onNav(NavItem item) {
    if (item == _music) {
      scrollToTop();
    } else if (item == _contact) {
      scrollToKey(item.key);
    } else {
      // About and Work live on the home page, which sits under this one.
      Navigator.pop(context, item.label);
    }
  }

  @override
  Widget build(BuildContext context) => PageShell(
    scroll: scroll,
    items: [_about, _work, _music, _contact],
    onNav: _onNav,
    onLogo: () => Navigator.pop(context),
    children: [
      const MusicSection(),
      KeyedSubtree(key: _contact.key, child: const ContactSection()),
    ],
  );
}
