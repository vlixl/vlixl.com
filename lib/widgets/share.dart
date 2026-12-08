import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

import '../theme/palette.dart';
import '../theme/theme.dart';
import 'hover.dart';

/// The full address of a page on this site, like
/// `https://vlixl.com/writing/let-there`.
String siteUrl(String path) => '${Uri.base.origin}$path';

/// On a phone or tablet with a share menu, opens it for [url]. Everywhere
/// else, copies [url]. Returns whether it was copied (so the button can say
/// so); false when the share menu handled it.
Future<bool> shareOrCopy(String url, {required String title}) async {
  final nav = web.window.navigator;
  final touch = web.window.matchMedia('(pointer: coarse)').matches;
  if (touch && nav.has('share')) {
    try {
      await nav.share(web.ShareData(title: title, url: url)).toDart;
    } catch (_) {
      // Closed without sharing: nothing to do.
    }
    return false;
  }
  return copyText(url);
}

/// Copies [text]. Returns whether it worked, so nothing claims "Copied"
/// when the browser refused.
Future<bool> copyText(String text) async {
  try {
    await web.window.navigator.clipboard.writeText(text).toDart;
    return true;
  } catch (_) {
    // Some browsers only allow the older way below.
  }
  final field = web.HTMLTextAreaElement()
    ..value = text
    ..style.position = 'fixed'
    ..style.opacity = '0';
  web.document.body!.append(field);
  field.select();
  try {
    return web.document.execCommand('copy');
  } catch (_) {
    return false;
  } finally {
    field.remove();
  }
}

/// Runs a copy (or share) on tap, then reports `done` for two seconds so
/// [builder] can show "Copied".
class CopyAction extends StatefulWidget {
  const CopyAction({super.key, required this.action, required this.builder});

  /// Copies or shares; returns whether to show the "done" state.
  final Future<bool> Function() action;

  final Widget Function(BuildContext context, bool done, VoidCallback onTap)
  builder;

  @override
  State<CopyAction> createState() => _CopyActionState();
}

class _CopyActionState extends State<CopyAction> {
  bool _done = false;
  Timer? _reset;

  Future<void> _run() async {
    if (!await widget.action() || !mounted) return;
    setState(() => _done = true);
    _reset?.cancel();
    _reset = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _done = false);
    });
  }

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _done, _run);
}

/// Small share icon for a piece of writing (or anything with a page). Shows
/// "Link copied" after copying.
class ShareButton extends StatelessWidget {
  const ShareButton({
    super.key,
    required this.path,
    required this.title,
    this.color = Palette.inkSoft,
    this.hoverColor = Palette.orange,
    this.label = true,
  });

  /// The page's address on the site, like `/writing/let-there`.
  final String path;

  /// What the share menu calls it.
  final String title;
  final Color color;
  final Color hoverColor;

  /// Whether to show "SHARE" next to the icon.
  final bool label;

  @override
  Widget build(BuildContext context) => CopyAction(
    action: () => shareOrCopy(siteUrl(path), title: title),
    builder: (context, done, onTap) => Hover(
      onTap: onTap,
      builder: (context, hover) {
        final c = done || hover ? hoverColor : color;
        return Semantics(
          button: true,
          label: done ? 'Link copied' : 'Share $title',
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  done ? Icons.check_rounded : Icons.ios_share_rounded,
                  size: 18,
                  color: c,
                ),
                if (label || done) ...[
                  const SizedBox(width: 8),
                  Text(
                    done ? 'LINK COPIED' : 'SHARE',
                    style: AppText.label(color: c, size: 12),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    ),
  );
}
