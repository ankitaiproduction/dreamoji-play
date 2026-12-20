import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/emoji_sets.dart';

/// The Dreamoji layer: emoji float up the screen while the song plays.
/// Turn it off with the emoji button and it disappears completely.
class EmojiStage extends StatefulWidget {
  const EmojiStage({
    super.key,
    required this.enabled,
    required this.emojiSet,
    required this.seed,
  });

  final bool enabled;
  final EmojiSet emojiSet;
  final int seed;

  @override
  State<EmojiStage> createState() => _EmojiStageState();
}

class _Particle {
  const _Particle({
    required this.glyph,
    required this.x,
    required this.delay,
    required this.size,
    required this.drift,
    required this.spin,
  });

  final String glyph;
  final double x;
  final double delay;
  final double size;
  final double drift;
  final double spin;
}

class _EmojiStageState extends State<EmojiStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  List<_Particle> _particles = const <_Particle>[];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();
    _buildParticles();
  }

  void _buildParticles() {
    final random = math.Random(widget.seed);
    final glyphs = widget.emojiSet.glyphs;
    _particles = List<_Particle>.generate(16, (i) {
      return _Particle(
        glyph: glyphs[i % glyphs.length],
        x: random.nextDouble(),
        delay: random.nextDouble(),
        size: 16 + random.nextDouble() * 22,
        drift: (random.nextDouble() - 0.5) * 0.25,
        spin: (random.nextDouble() - 0.5) * 0.9,
      );
    });
  }

  @override
  void didUpdateWidget(covariant EmojiStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seed != widget.seed ||
        oldWidget.emojiSet.name != widget.emojiSet.name) {
      _buildParticles();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return const SizedBox.shrink();
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return Stack(
                children: [
                  for (final p in _particles) _particle(p, width, height),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _particle(_Particle p, double width, double height) {
    final t = (_controller.value + p.delay) % 1.0;
    final top = height * (1.06 - t * 1.20);
    final sway = math.sin((t + p.delay) * math.pi * 2) * width * 0.05;
    final left = (p.x + p.drift * t) * width + sway;
    final fade = math.sin(t * math.pi).clamp(0.0, 1.0).toDouble();
    return Positioned(
      left: left,
      top: top,
      child: Opacity(
        opacity: fade,
        child: Transform.rotate(
          angle: p.spin * t * math.pi,
          child: Text(p.glyph, style: TextStyle(fontSize: p.size)),
        ),
      ),
    );
  }
}
