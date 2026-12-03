// File overview: Widgets/Confetti Burst. This file contains the UI or logic for this part of EskwelaVerse.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Small confetti animation: colored squares fall once (about 3 seconds)
/// and fade out. Put it in a Stack over a card (Positioned.fill).
/// Give it a new Key to play it again.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key});

  @override
  // Creates the mutable State object used to manage this widget’s interactive UI.
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

// _ConfettiBurstState groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  static const List<Color> _colors = [
    Color(0xFFFBBF24),
    Color(0xFFF97316),
    Color(0xFFEF4444),
    Color(0xFF14B8A6),
    Color(0xFF3B82F6),
    Color(0xFFA855F7),
    Color(0xFFEC4899),
  ];

  late final AnimationController _controller;
  late final List<_Piece> _pieces;

  @override
  // Initializes screen-only state and controllers when this widget state is first created.
  void initState() {
    super.initState();
    final math.Random random = math.Random();
    _pieces = List<_Piece>.generate(40, (int index) {
      return _Piece(
        x: random.nextDouble(),
        delay: random.nextDouble() * 0.3,
        speed: 0.65 + random.nextDouble() * 0.35,
        size: 5 + random.nextDouble() * 5,
        color: _colors[random.nextInt(_colors.length)],
        phase: random.nextDouble() * math.pi * 2,
        sway: 8 + random.nextDouble() * 16,
      );
    });
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..forward();
  }

  @override
  // Releases controllers or animation resources when this widget is removed.
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) {
          return CustomPaint(
            painter: _ConfettiPainter(_pieces, _controller.value),
          );
        },
      ),
    );
  }
}

// _Piece groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _Piece {
  const _Piece({
    required this.x,
    required this.delay,
    required this.speed,
    required this.size,
    required this.color,
    required this.phase,
    required this.sway,
  });

  final double x; // 0..1 across the width
  final double delay; // 0..0.3 of the animation
  final double speed; // how far it falls (0.65..1 of the height)
  final double size;
  final Color color;
  final double phase;
  final double sway;
}

// _ConfettiPainter groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.progress);

  final List<_Piece> pieces;
  final double progress;

  @override
  // Draws the custom visual elements on the canvas using the current size and animation state.
  void paint(Canvas canvas, Size size) {
    for (final _Piece piece in pieces) {
      final double t = ((progress - piece.delay) / (1 - piece.delay))
          .clamp(0.0, 1.0)
          .toDouble();
      if (t <= 0 || t >= 1) {
        continue;
      }

      final double x =
          piece.x * size.width + math.sin(t * 6 + piece.phase) * piece.sway;
      final double y = t * piece.speed * size.height;
      final double fade = t < 0.7 ? 1.0 : (1 - (t - 0.7) / 0.3);

      final Paint paint = Paint()
        ..color = piece.color.withAlpha((255 * fade).round());

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * 8 + piece.phase);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: piece.size,
          height: piece.size,
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  // Tells Flutter whether changes to the painter’s inputs require another paint pass.
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
