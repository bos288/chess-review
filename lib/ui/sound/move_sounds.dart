/// Move and capture sounds for stepping through a review: the "sfx" set by
/// Enigmahack from Lichess (AGPL-3.0-or-later; see assets/sounds/README.md).
/// They mix with other audio and, on iOS, stay quiet when the ring/silent
/// switch is on.
library;

import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

class MoveSounds {
  AudioPool? _move;
  AudioPool? _capture;
  Future<void>? _loading;

  /// Set after a failure (no audio plugin in tests, no audio device): the
  /// review works the same without sound.
  bool _broken = false;

  Future<void> _load() async {
    final context = AudioContextConfig(
      focus: AudioContextConfigFocus.mixWithOthers,
      respectSilence: true,
    ).build();
    _move = await AudioPool.create(
      source: AssetSource('sounds/move.mp3'),
      maxPlayers: 3,
      audioContext: context,
    );
    _capture = await AudioPool.create(
      source: AssetSource('sounds/capture.mp3'),
      maxPlayers: 3,
      audioContext: context,
    );
  }

  /// Plays without waiting; never throws.
  void play({required bool capture}) {
    if (_broken) return;
    unawaited(() async {
      try {
        await (_loading ??= _load());
        await (capture ? _capture : _move)?.start();
      } catch (_) {
        _broken = true;
      }
    }());
  }

  Future<void> dispose() async {
    try {
      await _move?.dispose();
      await _capture?.dispose();
    } catch (_) {
      // Nothing to release.
    }
  }
}
