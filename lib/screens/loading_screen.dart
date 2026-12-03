// File overview: Screens/Loading Screen. This file contains the UI or logic for this part of EskwelaVerse.

import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

/// What the loading screen shows and where it goes next.
class LoadingArgs {
  const LoadingArgs({required this.message, required this.nextRoute});

  final String message;
  final String nextRoute;
}

/// Transition screen: spinning arcs around the logo, then opens [nextRoute].
class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key, required this.args});

  final LoadingArgs args;

  @override
  // Creates the mutable State object used to manage this widget’s interactive UI.
  State<LoadingScreen> createState() => _LoadingScreenState();
}

// _LoadingScreenState groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _LoadingScreenState extends State<LoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  Timer? _timer;

  @override
  // Initializes screen-only state and controllers when this widget state is first created.
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) {
        return;
      }
      Navigator.pushReplacementNamed(context, widget.args.nextRoute);
    });
  }

  @override
  // Releases controllers or animation resources when this widget is removed.
  void dispose() {
    _timer?.cancel();
    _spin.dispose();
    super.dispose();
  }

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 160,
              height: 160,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  RotationTransition(
                    turns: _spin,
                    child: CustomPaint(
                      size: const Size.square(160),
                      painter: _ArcPainter(color: p.primary),
                    ),
                  ),
                  const LogoMark(),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text(
              widget.args.message,
              style: TextStyle(color: p.muted, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two rounded arcs (one strong, one faded) that rotate around the logo.
class _ArcPainter extends CustomPainter {
  const _ArcPainter({required this.color});

  final Color color;

  @override
  // Draws the custom visual elements on the canvas using the current size and animation state.
  void paint(Canvas canvas, Size size) {
    final Rect rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.width / 2 - 8,
    );

    final Paint strong = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = color;
    final Paint soft = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = color.withAlpha(90);

    canvas.drawArc(rect, -math.pi * 0.85, math.pi * 0.7, false, strong);
    canvas.drawArc(rect, math.pi * 0.15, math.pi * 0.7, false, soft);
  }

  @override
  // Tells Flutter whether changes to the painter’s inputs require another paint pass.
  bool shouldRepaint(_ArcPainter oldDelegate) => oldDelegate.color != color;
}
