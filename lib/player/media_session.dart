import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import '../data/content.dart';
import '../widgets/share.dart';
import 'player_controller.dart';

/// Shows what's playing outside the page, through the browser's Media
/// Session: on a phone's lock screen and notification shade, in the
/// browser's media controls, and for keyboard and headphone media keys.
/// Their buttons drive the same [PlayerController] as the page.
class MediaSessionBridge {
  MediaSessionBridge(this.player) {
    if (!web.window.navigator.has('mediaSession')) return;
    _session = web.window.navigator.mediaSession;
    _on('play', () {
      if (!player.playing) player.toggle();
    });
    _on('pause', () {
      if (player.playing) player.toggle();
    });
    _on('nexttrack', player.next);
    _on('previoustrack', player.previous);
    _on('stop', player.close);
    _onDetails('seekto', (d) {
      final to = d.seekTime;
      final total = player.duration.inMilliseconds;
      if (to != null && total > 0) player.seek((to * 1000 / total).clamp(0, 1));
    });
    player.addListener(_sync);
  }

  final PlayerController player;
  web.MediaSession? _session;

  Release? _shown;
  bool? _wasPlaying;
  Duration? _knownDuration;
  Duration _lastPosition = Duration.zero;

  /// The picture shown with every track, until releases have real covers.
  static String get _artwork => siteUrl('/icons/Icon-512.png');

  void _on(String action, void Function() run) =>
      _onDetails(action, (_) => run());

  void _onDetails(String action, void Function(_ActionDetails details) run) {
    try {
      _session!.setActionHandler(action, run.toJS);
    } catch (_) {
      // This browser doesn't support that button; the others still work.
    }
  }

  /// Runs on every player change, but only talks to the browser when
  /// something it shows has changed (not on every position tick).
  void _sync() {
    final session = _session!;
    final r = player.release;
    if (r != _shown) {
      _shown = r;
      session.metadata = r == null
          ? null
          : web.MediaMetadata(
              web.MediaMetadataInit(
                title: r.title,
                artist: Content.name,
                album: 'vlixl',
                artwork: [
                  web.MediaImage(
                    src: _artwork,
                    sizes: '512x512',
                    type: 'image/png',
                  ),
                ].toJS,
              ),
            );
    }
    // Position normally moves in small steps; a big jump means a seek.
    final jumped =
        (player.position - _lastPosition).abs() > const Duration(seconds: 2);
    _lastPosition = player.position;
    if (player.playing != _wasPlaying ||
        player.duration != _knownDuration ||
        jumped ||
        r == null) {
      _wasPlaying = player.playing;
      _knownDuration = player.duration;
      session.playbackState = r == null
          ? 'none'
          : (player.playing ? 'playing' : 'paused');
      _syncPosition(session);
    }
  }

  /// Tells the browser how long the track is and where it is, so the lock
  /// screen shows a progress bar. The browser keeps it moving by itself.
  void _syncPosition(web.MediaSession session) {
    final total = player.duration.inMilliseconds / 1000;
    if (total <= 0) return;
    try {
      session.setPositionState(
        web.MediaPositionState(
          duration: total,
          playbackRate: 1,
          position: (player.position.inMilliseconds / 1000).clamp(0, total),
        ),
      );
    } catch (_) {
      // Older browsers without position support still show the controls.
    }
  }
}

/// What the browser passes to a button handler. Only `seekTime` (for
/// "seekto") is needed.
extension type _ActionDetails._(JSObject _) implements JSObject {
  external double? get seekTime;
}
