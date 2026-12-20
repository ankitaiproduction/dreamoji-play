import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/song.dart';
import '../services/favourites_store.dart';
import '../services/player_controller.dart';
import '../services/song_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/mini_player.dart';
import '../widgets/song_tile.dart';
import 'now_playing_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SongRepository _repository = SongRepository();

  List<Song> _songs = const <Song>[];
  bool _loading = true;
  String? _error;
  bool _favouritesOnly = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final granted = await _repository.ensurePermission();
      if (!granted) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _error = 'Dreamoji Play needs music permission to read the songs '
              'stored on this phone.';
        });
        return;
      }
      final songs = await _repository.loadSongs();
      if (!mounted) return;
      setState(() {
        _songs = songs;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not read songs: $error';
      });
    }
  }

  Future<void> _openPlayer(List<Song> list, int index) async {
    await context.read<PlayerController>().loadQueue(list, index);
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const NowPlayingScreen()),
    );
  }

  Future<void> _shuffleAll(List<Song> list) async {
    final shuffled = List<Song>.of(list)..shuffle();
    await context.read<PlayerController>().loadQueue(shuffled, 0);
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const NowPlayingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favourites = context.watch<FavouritesStore>();
    final visible = _favouritesOnly
        ? _songs.where((s) => favourites.contains(s.id)).toList()
        : _songs;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _Header(songCount: _songs.length),
            _FilterBar(
              favouritesOnly: _favouritesOnly,
              onChanged: (value) => setState(() => _favouritesOnly = value),
              onShuffleAll: visible.isEmpty ? null : () => _shuffleAll(visible),
            ),
            Expanded(child: _body(visible)),
            const MiniPlayer(),
          ],
        ),
      ),
    );
  }

  Widget _body(List<Song> visible) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return _Message(
        icon: Icons.folder_off_outlined,
        text: _error!,
        actionLabel: 'Try again',
        onAction: _load,
      );
    }
    if (visible.isEmpty) {
      return _Message(
        icon: Icons.music_note_outlined,
        text: _favouritesOnly
            ? 'No favourites yet. Tap the heart on any song.'
            : 'No songs found on this phone.',
        actionLabel: 'Rescan',
        onAction: _load,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      itemCount: visible.length,
      itemBuilder: (context, i) {
        return SongTile(
          song: visible[i],
          onTap: () => _openPlayer(visible, i),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.songCount});

  final int songCount;

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerController>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 10, 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShaderMask(
                  shaderCallback: (rect) => AppColors.gradient.createShader(rect),
                  child: Text('Dreamoji Play', style: AppText.hero),
                ),
                const SizedBox(height: 2),
                Text('$songCount songs on this phone', style: AppText.caption),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Emoji mode',
            onPressed: player.toggleEmojiMode,
            icon: Icon(
              player.emojiMode
                  ? Icons.emoji_emotions
                  : Icons.emoji_emotions_outlined,
              color: player.emojiMode ? AppColors.accent : AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.favouritesOnly,
    required this.onChanged,
    required this.onShuffleAll,
  });

  final bool favouritesOnly;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onShuffleAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          _Pill(
            label: 'All songs',
            selected: !favouritesOnly,
            onTap: () => onChanged(false),
          ),
          const SizedBox(width: 8),
          _Pill(
            label: 'Favourites',
            selected: favouritesOnly,
            onTap: () => onChanged(true),
          ),
          const Spacer(),
          TextButton.icon(
            onPressed: onShuffleAll,
            icon: const Icon(Icons.shuffle, size: 18),
            label: const Text('Shuffle all'),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          style: AppText.caption.copyWith(
            color: selected ? Colors.white : AppColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.text,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String text;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.muted),
            const SizedBox(height: 14),
            Text(text, textAlign: TextAlign.center, style: AppText.caption),
            const SizedBox(height: 14),
            FilledButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}
