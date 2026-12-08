import 'package:material_ui/material_ui.dart';

/// Tracks mouse hover and rebuilds with it, so hover effects don't each need
/// their own StatefulWidget. With [onTap] it is also clickable.
class Hover extends StatefulWidget {
  const Hover({super.key, required this.builder, this.onTap});

  final Widget Function(BuildContext context, bool hover) builder;
  final VoidCallback? onTap;

  @override
  State<Hover> createState() => _HoverState();
}

class _HoverState extends State<Hover> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final child = widget.builder(context, _hover);
    return MouseRegion(
      cursor: widget.onTap == null
          ? MouseCursor.defer
          : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: widget.onTap == null
          ? child
          : GestureDetector(onTap: widget.onTap, child: child),
    );
  }
}
