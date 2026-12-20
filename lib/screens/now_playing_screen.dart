import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:provider/provider.dart';

import '../data/emoji_sets.dart';
import '../models/song.dart';
import '../services/lyrics_store.dart';
import '../services/player_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/emoji_stage.dart';
import '../widgets/lyrics_view.dart';
import '../widgets/player_controls.dart';

class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  final LyricsStore _lyricsStore = LyricsStore();

  late final PlayerController _player;
  List<LyricLine> _lines = const <LyricLine>[];
  int _loadedSongId = -1;
  bool _lyricsOn = false;

  @override
  void initState() {
    super.initState();
    _player = context.read<PlayerController>();
    _player.addListener(_onPlayerChanged);
    _loadLyricsForCurrent();
  }

  @override
  void dispose() {
    _player.removeListener(_onPlayerChanged);
    super.dispose();
  }

  void _onPlayerChanged() {
    final song = _player.current;
    if (song == null || song.id == _loadedSongId) return;
    _loadLyrics(song.id);
  }

  void _loadLyricsForCurrent() {
    final song = _player.current;
    if (song == null) return;
    _loadLyrics(song.id);
  }

  Future<void> _loadLyrics(int songId) async {
    final raw = await _lyricsStore.read(songId);
    if (!mounted) return;
    setState(() {
      _loadedSongId = songId;
      _lines = raw == null ? const <LyricLine>[] : LyricsStore.parse(raw);
    });
  }

  Future<void> _pasteLyrics() async {
    final song = _player.current;
    if (song == null) return;
    final controller = TextEditingController();
    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Paste LRC lyrics'),
        content: TextField(
          controller: controller,
          maxLines: 8,
          decoration: const InputDecoration(
            hintText: '[00:12.30] First line\n[00:18.90] Second line',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (shouldSave == true && controller.text.trim().isNotEmpty) {
      await _lyricsStore.write(song.id, controller.text.trim());
      await _loadLyrics(song.id);
    }
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerController>();
    final song = player.current;
    if (song == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final stage = emojiSetForSong(song.title, song.artist);

    return Scaffold(
      body: Stack(
        children: [
          _Background(songId: song.id),
          EmojiStage(
            enabled: player.emojiMode,
            emojiSet: stage,
            seed: song.id,
          ),
          SafeArea(
            child: Column(
              children: [
                _TopBar(song: song),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                    child: Column(
                      children: [
                        _Artwork(songId: song.id, playing: player.isPlaying),
                        const SizedBox(height: 22),
                        Text(
                          song.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.songTitle,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          song.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.caption,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 150,
                          child: _lyricsOn
                              ? StreamBuilder<Duration>(
                                  stream: player.player.positionStream,
                                  builder: (context, snapshot) {
                                    return LyricsView(
                                      lines: _lines,
                                      position:
                                          snapshot.data ?? Duration.zero,
                                      onAddLyrics: _pasteLyrics,
                                    );
                                  },
                                )
                              : _EmojiHint(stage: stage),
                        ),
                        const SizedBox(height: 8),
                        PlayerControls(
                          lyricsOn: _lyricsOn,
                          onToggleLyrics: () =>
                              setState(() => _lyricsOn = !_lyricsOn),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.song});

  final Song song;

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerController>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 30),
          ),
          Expanded(
            child: Column(
              children: [
                Text('NOW PLAYING', style: AppText.caption),
                Text(song.album, style: AppText.caption),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: player.toggleEmojiMode,
            icon: Icon(
              player.emojiMode
                  ? Icons.emoji_emotions
                  : Icons.emoji_emotions_outlined,
              size: 18,
              color: player.emojiMode ? AppColors.accent : AppColors.muted,
            ),
            label: Text(
              player.emojiMode ? 'Emoji on' : 'Emoji off',
              style: AppText.caption.copyWith(
                color: player.emojiMode ? AppColors.accent : AppColors.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Artwork extends StatelessWidget {
  const _Artwork({required this.songId, required this.playing});

  final int songId;
  final bool playing;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: playing ? 1.0 : 0.94,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOut,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [
            BoxShadow(
              color: Color(0x59000000),
              blurRadius: 40,
              offset: Offset(0, 18),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: AspectRatio(
            aspectRatio: 1,
            child: QueryArtworkWidget(
              id: songId,
              type: ArtworkType.AUDIO,
              artworkFit: BoxFit.cover,
              nullArtworkWidget: const DecoratedBox(
                decoration: BoxDecoration(gradient: AppColors.gradient),
                child: Icon(Icons.music_note, size: 72, color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmojiHint extends StatelessWidget {
  const _EmojiHint({required this.stage});

  final EmojiSet stage;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(stage.glyphs.join('  '), style: const TextStyle(fontSize: 26)),
          const SizedBox(height: 10),
          Text('${stage.name} stage', style: AppText.title),
          const SizedBox(height: 4),
          Text('Tap the lyrics button to read the song',
              style: AppText.caption),
        ],
      ),
    );
  }
}

class _Background extends StatelessWidget {
  const _Background({required this.songId});

  final int songId;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(decoration: BoxDecoration(gradient: AppColors.bgGradient)),
          Opacity(
            opacity: 0.35,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 42, sigmaY: 42),
              child: QueryArtworkWidget(
                id: songId,
                type: ArtworkType.AUDIO,
                artworkFit: BoxFit.cover,
                nullArtworkWidget: const SizedBox.shrink(),
              ),
            ),
          ),
          const DecoratedBox(decoration: BoxDecoration(gradient: AppColors.scrim)),
        ],
      ),
    );
  }
}
