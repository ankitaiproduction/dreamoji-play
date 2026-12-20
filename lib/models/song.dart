import 'package:on_audio_query/on_audio_query.dart';

/// One playable track. Kept independent of the audio package so that an
/// online/streaming track can be added later with the same fields.
class Song {
  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.path,
    required this.duration,
  });

  final int id;
  final String title;
  final String artist;
  final String album;
  final String path;
  final Duration duration;

  factory Song.fromModel(SongModel model) {
    return Song(
      id: model.id,
      title: model.title,
      artist: model.artist ?? 'Unknown artist',
      album: model.album ?? 'Unknown album',
      path: model.data,
      duration: Duration(milliseconds: model.duration ?? 0),
    );
  }

  String get durationLabel {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
