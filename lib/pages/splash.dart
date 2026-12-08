import 'dart:async';

import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../data/content.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';
import '../widgets/logo_mark.dart';

/// Loading screen shown on first launch.
///
/// The logo assembles from its shards while the spectrum bar fills
/// underneath. Meanwhile the site's fonts are downloaded, so the page never
/// appears with a fallback font. When both are done the splash fades out and
/// reveals [child].
class SplashGate extends StatefulWidget {
  const SplashGate({super.key, required this.child});
  final Widget child;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> with TickerProviderStateMixin {
  /// Drives the logo assembly and the color bar. It runs at least once in full,
  /// so the splash never just flickers.
  late final _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  /// Fades the splash away once loading is done.
  late final _exit = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );

  bool _ready = false;
  bool _gone = false;

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Started here, not in initState: precacheImage needs the context.
    if (!_started) {
      _started = true;
      _load();
    }
  }

  Future<void> _load() async {
    // Touch every text style once so google_fonts starts downloading them.
    AppText.display(10);
    AppText.heading(10);
    AppText.body(10);
    AppText.body(10, weight: FontWeight.w700);
    AppText.label();
    AppText.wordmark(10);

    final fonts = GoogleFonts.pendingFonts().timeout(
      const Duration(seconds: 4),
      onTimeout: () => const [],
    );
    // Decode the landing photo now so it is on screen the moment the splash
    // lifts.
    final photo = precacheImage(const AssetImage(Content.heroPhoto), context);
    try {
      await Future.wait<void>([_intro.forward().orCancel, fonts, photo]);
    } on TickerCanceled {
      return; // The splash was removed before it finished.
    }
    if (!mounted) return;

    setState(() => _ready = true);
    await _exit.forward();
    if (mounted) setState(() => _gone = true);
  }

  @override
  void dispose() {
    _intro.dispose();
    _exit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // The page is only built once loading is done, so its own entrance
        // animations play as the splash lifts.
        if (_ready) Positioned.fill(child: widget.child),
        if (!_gone)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: Listenable.merge([_intro, _exit]),
              builder: (context, _) => _SplashView(
                progress: _intro.value,
                exit: Curves.easeInCubic.transform(_exit.value),
              ),
            ),
          ),
      ],
    );
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView({required this.progress, required this.exit});

  /// 0..1 intro progress.
  final double progress;

  /// 0..1 exit progress.
  final double exit;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final logo = (size.shortestSide * 0.22).clamp(84.0, 150.0);

    return IgnorePointer(
      ignoring: exit > 0,
      child: Opacity(
        opacity: 1 - exit,
        child: ColoredBox(
          color: Palette.paper,
          child: Center(
            child: Transform.scale(
              scale: 1 + exit * 0.15,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LogoMark(size: logo, assemble: progress),
                  SizedBox(height: logo * 0.4),
                  _SpectrumLoader(width: logo * 1.4, progress: progress),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The 7-color strip, each segment snapping in one after another.
class _SpectrumLoader extends StatelessWidget {
  const _SpectrumLoader({required this.width, required this.progress});
  final double width;
  final double progress;

  @override
  Widget build(BuildContext context) {
    const n = 7;
    return SizedBox(
      width: width,
      height: 6,
      child: Row(
        children: [
          for (var i = 0; i < n; i++)
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: ((progress * n) - i).clamp(0.0, 1.0),
                  heightFactor: 1,
                  child: ColoredBox(color: Palette.spectrum[i]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
