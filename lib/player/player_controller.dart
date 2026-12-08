import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';

import '../data/content.dart';

/// Global playback state for the site.
///
/// Tracks with an [Track.audioUrl] play for real through `audioplayers`.
/// Tracks without one run in "preview mode": the UI behaves exactly as if
/// audio were playing, so the site feels alive before files are uploaded.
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
  Timer? _sim;

  Release? _release;
  int _index = 0;
  bool _playing = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  Release? get release => _release;
  Track? get track => _release?.tracks[_index];
  int get index => _index;
  bool get playing => _playing;
  Duration get position => _position;
  Duration get duration => _duration;
  double get progress => _duration.inMilliseconds == 0
      ? 0
      : (_position.inMilliseconds / _duration.inMilliseconds).clamp(0, 1);

  bool isCurrent(Release r, [int? i]) =>
      _release == r && (i == null || _index == i);

  Future<void> play(Release r, [int i = 0]) async {
    if (isCurrent(r, i)) return toggle();
    _release = r;
    _index = i;
    _position = Duration.zero;
    _duration = r.tracks[i].duration;
    await _start();
  }

  Future<void> toggle() async {
    if (_release == null) return play(Content.featured);
    _playing ? await _pause() : await _resume();
  }

  Future<void> next() async {
    final r = _release;
    if (r == null) return;
    if (_index + 1 < r.tracks.length) {
      await play(r, _index + 1);
    } else {
      final ri = Content.releases.indexOf(r);
      await play(Content.releases[(ri + 1) % Content.releases.length]);
    }
  }

  Future<void> previous() async {
    final r = _release;
    if (r == null) return;
    if (_position.inSeconds > 3 || _index == 0) {
      await seek(0);
    } else {
      await play(r, _index - 1);
    }
  }

  Future<void> seek(double fraction) async {
    _position = _duration * fraction;
    if (track?.audioUrl != null) await _audio.seek(_position);
    notifyListeners();
  }

  /// Stops playback and hides the player bar.
  Future<void> close() async {
    _sim?.cancel();
    _playing = false;
    _release = null;
    _index = 0;
    _position = Duration.zero;
    _duration = Duration.zero;
    notifyListeners();
    await _audio.stop();
  }

  Future<void> _start() async {
    _sim?.cancel();
    await _audio.stop();
    final url = track!.audioUrl;
    _playing = true;
    notifyListeners();
    if (url != null) {
      await _audio.play(
        url.startsWith('http')
            ? UrlSource(url)
            : AssetSource(url.replaceFirst('assets/', '')),
      );
    } else {
      _startSim();
    }
  }

  Future<void> _pause() async {
    _playing = false;
    _sim?.cancel();
    if (track?.audioUrl != null) await _audio.pause();
    notifyListeners();
  }

  Future<void> _resume() async {
    _playing = true;
    if (track?.audioUrl != null) {
      await _audio.resume();
    } else {
      _startSim();
    }
    notifyListeners();
  }

  void _startSim() {
    _sim?.cancel();
    const tick = Duration(milliseconds: 250);
    _sim = Timer.periodic(tick, (_) {
      _position += tick;
      if (_position >= _duration) {
        next();
      } else {
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _sim?.cancel();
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
