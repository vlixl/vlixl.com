import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';

import '../data/content.dart';

/// Global playback state for the site: which release is playing, and where.
class PlayerController extends ChangeNotifier {
  PlayerController() {
    _audio.onPositionChanged.listen((p) {
      _position = p;
      notifyListeners();
    });
    _audio.onDurationChanged.listen((d) {
      _duration = d;
      notifyListeners();
    });
    _audio.onPlayerComplete.listen((_) => next());
  }

  final _audio = AudioPlayer();

  Release? _release;
  bool _playing = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  Release? get release => _release;
  bool get playing => _playing;
  Duration get position => _position;
  Duration get duration => _duration;
  double get progress => _duration.inMilliseconds == 0
      ? 0
      : (_position.inMilliseconds / _duration.inMilliseconds).clamp(0, 1);

  /// Whether [r] is loaded in the player, playing or paused.
  bool isCurrent(Release r) => _release == r;

  /// Whether [r] is the one playing right now.
  bool isPlaying(Release r) => _release == r && _playing;

  /// Plays [r], or pauses and resumes it if it's already loaded.
  Future<void> play(Release r) async {
    if (isCurrent(r)) return toggle();
    _release = r;
    _position = Duration.zero;
    _duration = r.duration;
    _playing = true;
    notifyListeners();
    await _audio.stop();
    final url = r.audioUrl;
    await _audio.play(
      url.startsWith('http')
          ? UrlSource(url)
          : AssetSource(url.replaceFirst('assets/', '')),
    );
  }

  Future<void> toggle() async {
    if (_release == null) return play(Content.featured);
    _playing = !_playing;
    notifyListeners();
    _playing ? await _audio.resume() : await _audio.pause();
  }

  Future<void> next() => _step(1);

  /// Restarts the track, or goes to the one before if it just started.
  Future<void> previous() async {
    if (_position.inSeconds > 3) return seek(0);
    await _step(-1);
  }

  Future<void> _step(int by) async {
    final r = _release;
    if (r == null) return;
    final all = Content.releases;
    await play(all[(all.indexOf(r) + by) % all.length]);
  }

  Future<void> seek(double fraction) async {
    _position = _duration * fraction;
    notifyListeners();
    await _audio.seek(_position);
  }

  /// Stops playback and hides the player bar.
  Future<void> close() async {
    _playing = false;
    _release = null;
    _position = Duration.zero;
    _duration = Duration.zero;
    notifyListeners();
    await _audio.stop();
  }

  @override
  void dispose() {
    _audio.dispose();
    super.dispose();
  }
}

String formatDuration(Duration d) {
  final m = d.inMinutes;
  final s = d.inSeconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}

/// Makes the controller available to the whole widget tree.
class PlayerScope extends InheritedNotifier<PlayerController> {
  const PlayerScope({
    super.key,
    required PlayerController controller,
    required super.child,
  }) : super(notifier: controller);

  static PlayerController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PlayerScope>()!.notifier!;

  /// Access without subscribing to rebuilds (for callbacks).
  static PlayerController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PlayerScope>()!.notifier!;
}
