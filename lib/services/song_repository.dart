import 'package:on_audio_query/on_audio_query.dart';

import '../models/song.dart';

/// Reads the songs stored on the phone. Only this file touches on_audio_query,
/// so switching to another source later means changing one class.
class SongRepository {
  final OnAudioQuery _query = OnAudioQuery();

  /// Asks for the music permission. On Android 13+ this is READ_MEDIA_AUDIO,
  /// on older versions it is READ_EXTERNAL_STORAGE.
  Future<bool> ensurePermission() async {
    if (await _query.permissionsStatus()) return true;
    await _query.permissionsRequest();
    return _query.permissionsStatus();
  }

  Future<List<Song>> loadSongs() async {
    final models = await _query.querySongs(
      sortType: SongSortType.TITLE,
      orderType: OrderType.ASC_OR_SMALLER,
      uriType: UriType.EXTERNAL,
      ignoreCase: true,
    );
    return models
        .where((m) => m.data.isNotEmpty)
        .where((m) => (m.duration ?? 0) > 15000)
        .map(Song.fromModel)
        .toList();
  }
}
