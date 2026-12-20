import 'package:flutter/material.dart';

import '../services/lyrics_store.dart';
import '../theme/app_theme.dart';

/// Shows the LRC lines and keeps the current line in the middle.
class LyricsView extends StatefulWidget {
  const LyricsView({
    super.key,
    required this.lines,
    required this.position,
    required this.onAddLyrics,
  });

  final List<LyricLine> lines;
  final Duration position;
  final VoidCallback onAddLyrics;

  @override
  State<LyricsView> createState() => _LyricsViewState();
}

class _LyricsViewState extends State<LyricsView> {
  final ScrollController _controller = ScrollController();
  int _active = -1;

  @override
  void didUpdateWidget(covariant LyricsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = LyricsStore.activeIndex(widget.lines, widget.position);
    if (next == _active) return;
    _active = next;
    if (next < 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_controller.hasClients) return;
      var target = next * 46.0 - 60;
      if (target < 0) target = 0;
      final limit = _controller.position.maxScrollExtent;
      if (target > limit) target = limit;
      _controller.animateTo(
        target,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.lines.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('No lyrics for this song yet', style: AppText.caption),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: widget.onAddLyrics,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Paste LRC lyrics'),
            ),
          ],
        ),
      );
    }
    return ShaderMask(
      shaderCallback: (rect) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          Colors.black,
          Colors.black,
          Colors.transparent,
        ],
        stops: [0.0, 0.2, 0.8, 1.0],
      ).createShader(rect),
      blendMode: BlendMode.dstIn,
      child: ListView.builder(
        controller: _controller,
        itemExtent: 46,
        itemCount: widget.lines.length,
        itemBuilder: (context, i) {
          final isActive = i == _active;
          return Center(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              style: isActive ? AppText.lyricActive : AppText.lyric,
              child: Text(
                widget.lines[i].text,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          );
        },
      ),
    );
  }
}
