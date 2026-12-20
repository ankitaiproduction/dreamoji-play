import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// One timed line of lyrics.
class LyricLine {
  const LyricLine(this.time, this.text);

  final Duration time;
  final String text;
}

/// Stores one .lrc file per song inside the app's own folder, so no extra
/// storage permission is needed, and turns LRC text into timed lines.
class LyricsStore {
  Future<Directory> _folder() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/lyrics');
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<String?> read(int songId) async {
    final dir = await _folder();
    final file = File('${dir.path}/$songId.lrc');
    if (!file.existsSync()) return null;
    return file.readAsString();
  }

  Future<void> write(int songId, String lrc) async {
    final dir = await _folder();
    await File('${dir.path}/$songId.lrc').writeAsString(lrc);
  }

  /// Parses LRC text such as:
  /// [00:12.30] First line
  /// [00:18.90][01:02.10] A line that repeats
  static List<LyricLine> parse(String lrc) {
    final tag = RegExp(r'\[(\d{1,2}):(\d{2})(?:[.:](\d{1,3}))?\]');
    final lines = <LyricLine>[];
    for (final raw in lrc.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      final matches = tag.allMatches(line).toList();
      if (matches.isEmpty) continue;
      final text = line.replaceAll(tag, '').trim();
      if (text.isEmpty) continue;
      for (final match in matches) {
        final minutes = int.parse(match.group(1)!);
        final seconds = int.parse(match.group(2)!);
        final fraction =
            int.parse((match.group(3) ?? '0').padRight(3, '0').substring(0, 3));
        lines.add(LyricLine(
          Duration(
            minutes: minutes,
            seconds: seconds,
            milliseconds: fraction,
          ),
          text,
        ));
      }
    }
    lines.sort((a, b) => a.time.compareTo(b.time));
    return lines;
  }

  /// The index of the line that should be highlighted right now.
  static int activeIndex(List<LyricLine> lines, Duration position) {
    var active = -1;
    for (var i = 0; i < lines.length; i++) {
      if (lines[i].time <= position) {
        active = i;
      } else {
        break;
      }
    }
    return active;
  }
}
