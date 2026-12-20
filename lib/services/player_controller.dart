import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../models/song.dart';

/// Owns the single AudioPlayer of the app and every playback action.
class PlayerController extends ChangeNotifier {
  final AudioPlayer player = AudioPlayer();

  List<Song> _queue = const <Song>[];
  int _index = 0;
  bool _ready = false;

  bool emojiMode = true;
  bool shuffleOn = false;
  LoopMode loopMode = LoopMode.off;

  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<int?>? _indexSub;
  StreamSubscription<Duration?>? _durationSub;

  PlayerController() {
    _stateSub = player.playerStateStream.listen((_) => notifyListeners());
    _indexSub = player.currentIndexStream.listen((i) {
      if (i != null && i >= 0 && i < _queue.length) {
        _index = i;
        notifyListeners();
      }
    });
    _durationSub = player.durationStream.listen((_) => notifyListeners());
  }

  List<Song> get queue => _queue;

  Song? get current {
    if (_queue.isEmpty) return null;
    if (_index < 0 || _index >= _queue.length) return _queue.first;
    return _queue[_index];
  }

  bool get isPlaying => player.playing;

  Duration get duration => player.duration ?? Duration.zero;

  /// Loads a list and starts the song at [startIndex].
  Future<void> loadQueue(List<Song> songs, int startIndex) async {
    if (songs.isEmpty) return;
    _queue = List<Song>.unmodifiable(songs);
    var start = startIndex;
    if (start < 0) start = 0;
    if (start >= songs.length) start = songs.length - 1;
    _index = start;
    _ready = true;
    notifyListeners();
        try {
      final playlist = ConcatenatingAudioSource(
        children: [
          for (final song in songs) AudioSource.file(song.path, tag: song),
        ],
      );
      await player.setAudioSource(playlist, initialPosition: Duration.zero);
      await player.setLoopMode(loopMode);
      await player.setShuffleModeEnabled(shuffleOn);
      if (start > 0) {
        await player.seek(Duration.zero, index: start);
      }
      unawaited(player.play());
    } catch (error) {
      debugPrint('Dreamoji could not play this song: $error');
    }
    notifyListeners();
  }

  Future<void> togglePlay() async {
    if (!_ready) return;
    if (player.playing) {
      await player.pause();
    } else {
      await player.play();
    }
    notifyListeners();
  }

  /// Used by the -10s and +10s buttons.
  Future<void> seekRelative(int seconds) async {
    if (!_ready) return;
    var target = player.position + Duration(seconds: seconds);
    if (target < Duration.zero) target = Duration.zero;
    final total = duration;
    if (total > Duration.zero && target > total) target = total;
    await player.seek(target);
    notifyListeners();
  }

  Future<void> next() async {
    if (!_ready) return;
    if (player.hasNext) {
      await player.seekToNext();
    } else if (_queue.isNotEmpty) {
      await player.seek(Duration.zero, index: 0);
    }
    notifyListeners();
  }

  Future<void> previous() async {
    if (!_ready) return;
    if (player.position.inSeconds > 3) {
      await player.seek(Duration.zero);
    } else if (player.hasPrevious) {
      await player.seekToPrevious();
    } else {
      await player.seek(Duration.zero);
    }
    notifyListeners();
  }

  Future<void> toggleShuffle() async {
    shuffleOn = !shuffleOn;
    await player.setShuffleModeEnabled(shuffleOn);
    notifyListeners();
  }

  Future<void> cycleLoopMode() async {
    if (loopMode == LoopMode.off) {
      loopMode = LoopMode.all;
    } else if (loopMode == LoopMode.all) {
      loopMode = LoopMode.one;
    } else {
      loopMode = LoopMode.off;
    }
    await player.setLoopMode(loopMode);
    notifyListeners();
  }

  void toggleEmojiMode() {
    emojiMode = !emojiMode;
    notifyListeners();
  }

  @override
  void dispose() {
    _stateSub?.cancel();
    _indexSub?.cancel();
    _durationSub?.cancel();
    player.dispose();
    super.dispose();
  }
}
