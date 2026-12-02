import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../prefs.dart';

/// مقطع صوتي في قائمة التشغيل.
class Track {
  final String url;
  final String title;
  final String subtitle;

  /// لتمكين زر «تحميل» في المشغل الكامل عندما يكون المصدر معروفاً.
  final int? moshafId;
  final int? surah;

  const Track({
    required this.url,
    required this.title,
    required this.subtitle,
    this.moshafId,
    this.surah,
  });
}

class PlayerState2 {
  final List<Track> queue;
  final int index;
  final bool playing;
  final bool loading;

  const PlayerState2({
    this.queue = const [],
    this.index = 0,
    this.playing = false,
    this.loading = false,
  });

  Track? get current =>
      (queue.isNotEmpty && index >= 0 && index < queue.length)
          ? queue[index]
          : null;

  PlayerState2 copyWith({
    List<Track>? queue,
    int? index,
    bool? playing,
    bool? loading,
  }) {
    return PlayerState2(
      queue: queue ?? this.queue,
      index: index ?? this.index,
      playing: playing ?? this.playing,
      loading: loading ?? this.loading,
    );
  }
}

class PlayerController extends Notifier<PlayerState2> {
  static final AudioPlayer _player = AudioPlayer();
  AudioPlayer get player => _player;
  StreamSubscription<ProcessingState>? _completionSub;
  StreamSubscription<bool>? _playingSub;

  @override
  PlayerState2 build() {
    _completionSub ??=
        _player.processingStateStream.listen((processingState) {
      if (processingState == ProcessingState.completed) {
        next();
      }
    });
    _playingSub ??= _player.playingStream.listen((playing) {
      if (state.current != null && !state.loading) {
        state = state.copyWith(playing: playing);
      }
    });
    return const PlayerState2();
  }

  Future<void> playQueue(List<Track> tracks, {int startAt = 0}) async {
    if (tracks.isEmpty) return;
    ref.read(appPrefsProvider).incrementListenSessions();
    state = PlayerState2(
        queue: tracks, index: startAt, playing: false, loading: true);
    await _load(startAt);
  }

  Future<void> _load(int index) async {
    final track = state.queue[index];
    state = state.copyWith(index: index, loading: true);
    try {
      if (track.url.startsWith('http')) {
        await _player.setUrl(track.url);
      } else {
        // ملف محلي محمَّل مسبقاً — يعمل دون اتصال.
        await _player.setFilePath(track.url);
      }
      state = state.copyWith(loading: false, playing: true);
      _player.play();
    } catch (_) {
      state = state.copyWith(loading: false, playing: false);
    }
  }

  Future<void> toggle() async {
    if (state.current == null) return;
    if (_player.playing) {
      await _player.pause();
      state = state.copyWith(playing: false);
    } else {
      _player.play();
      state = state.copyWith(playing: true);
    }
  }

  /// الانتقال المباشر لمقطع في القائمة (من ورقة قائمة التشغيل).
  Future<void> playAt(int index) async {
    if (index >= 0 && index < state.queue.length) {
      await _load(index);
    }
  }

  Future<void> seekBy(Duration offset) async {
    final target = _player.position + offset;
    await _player.seek(target < Duration.zero ? Duration.zero : target);
  }

  Future<void> next() async {
    if (state.index + 1 < state.queue.length) {
      await _load(state.index + 1);
    } else {
      await _player.pause();
      state = state.copyWith(playing: false);
    }
  }

  Future<void> previous() async {
    if (state.index > 0) {
      await _load(state.index - 1);
    } else {
      await _player.seek(Duration.zero);
    }
  }

  Future<void> stop() async {
    await _player.stop();
    state = const PlayerState2();
  }
}

final playerProvider =
    NotifierProvider<PlayerController, PlayerState2>(PlayerController.new);
