import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';

import '../services/favourites_store.dart';
import '../services/player_controller.dart';
import '../theme/app_theme.dart';

/// Slider + transport row + action row of the Now Playing screen.
class PlayerControls extends StatelessWidget {
  const PlayerControls({
    super.key,
    required this.lyricsOn,
    required this.onToggleLyrics,
  });

  final bool lyricsOn;
  final VoidCallback onToggleLyrics;

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerController>();
    final audio = player.player;
    final favourites = context.watch<FavouritesStore>();
    final song = player.current;
    final isFavourite = song != null && favourites.contains(song.id);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StreamBuilder<Duration>(
          stream: audio.positionStream,
          builder: (context, snapshot) {
            final position = snapshot.data ?? Duration.zero;
            final total = player.duration;
            var max = total.inMilliseconds.toDouble();
            if (max < 1) max = 1;
            var value = position.inMilliseconds.toDouble();
            if (value < 0) value = 0;
            if (value > max) value = max;
            return Column(
              children: [
                Slider(
                  value: value,
                  max: max,
                  onChanged: (v) {
                    audio.seek(Duration(milliseconds: v.round()));
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_clock(position), style: AppText.caption),
                      Text(_clock(total), style: AppText.caption),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _RoundButton(
              icon: Icons.shuffle,
              active: player.shuffleOn,
              onTap: player.toggleShuffle,
            ),
            _RoundButton(icon: Icons.skip_previous, onTap: player.previous),
            _PlayButton(playing: player.isPlaying, onTap: player.togglePlay),
            _RoundButton(icon: Icons.skip_next, onTap: player.next),
            _RoundButton(
              icon: Icons.repeat,
              active: player.loopMode != LoopMode.off,
              label: player.loopMode == LoopMode.one ? '1' : null,
              onTap: player.cycleLoopMode,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _RoundButton(
              icon: isFavourite ? Icons.favorite : Icons.favorite_border,
              active: isFavourite,
              onTap: () async {
                if (song != null) await favourites.toggle(song.id);
              },
            ),
            _RoundButton(
              icon: Icons.replay_10,
              onTap: () => player.seekRelative(-10),
            ),
            _RoundButton(
              icon: Icons.lyrics_outlined,
              active: lyricsOn,
              onTap: onToggleLyrics,
            ),
            _RoundButton(
              icon: Icons.forward_10,
              onTap: () => player.seekRelative(10),
            ),
            _RoundButton(
              icon: Icons.download_rounded,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Offline download arrives with online streaming in v2.',
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  String _clock(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.onTap,
    this.active = false,
    this.label,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool active;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 26,
      child: SizedBox(
        width: 46,
        height: 46,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              icon,
              size: 22,
              color: active ? AppColors.accent : AppColors.text,
            ),
            if (label != null)
              Positioned(
                bottom: 8,
                child: Text(
                  label!,
                  style: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.playing, required this.onTap});

  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72,
        height: 72,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.gradient,
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryGlow,
              blurRadius: 26,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Icon(
          playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
          size: 38,
          color: Colors.white,
        ),
      ),
    );
  }
}
