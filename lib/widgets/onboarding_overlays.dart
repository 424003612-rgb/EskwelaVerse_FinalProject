// File overview: Widgets/Onboarding Overlays. This file contains the UI or logic for this part of EskwelaVerse.

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Guest permissions explainer shown after the guest loading transition.
class GuestModeDialog extends StatelessWidget {
  const GuestModeDialog({super.key});

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Dialog(
      backgroundColor: p.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFFC52E), Color(0xFFF59E0B)],
              ),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 22,
                  backgroundColor: Color(0x55FFFFFF),
                  child: Icon(
                    Icons.info_outline,
                    color: Colors.white,
                    size: 27,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Guest Mode',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome! As a guest, you can:',
                  style: TextStyle(color: p.text, fontSize: 14),
                ),
                const SizedBox(height: 14),
                _GuestLine(
                  text: 'Browse and search schools',
                  allowed: true,
                  palette: p,
                ),
                _GuestLine(
                  text: 'View school details and reviews',
                  allowed: true,
                  palette: p,
                ),
                _GuestLine(text: 'Post reviews', allowed: false, palette: p),
                _GuestLine(
                  text: 'Save schools to bookmarks',
                  allowed: false,
                  palette: p,
                ),
                _GuestLine(
                  text: 'Add schools to decision wheel',
                  allowed: false,
                  palette: p,
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.navy,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: const Text('Got It'),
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

// _GuestLine groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _GuestLine extends StatelessWidget {
  const _GuestLine({
    required this.text,
    required this.allowed,
    required this.palette,
  });
  final String text;
  final bool allowed;
  final AppPalette palette;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Row(
      children: [
        Icon(
          allowed ? Icons.check : Icons.close,
          color: allowed ? AppColors.teal : AppColors.red,
          size: 19,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: palette.muted, fontSize: 14),
          ),
        ),
      ],
    ),
  );
}

/// Five-step spotlight tour for the primary bottom navigation.
class BottomNavTour extends StatelessWidget {
  const BottomNavTour({
    super.key,
    required this.step,
    required this.onBack,
    required this.onNext,
    required this.onFinish,
  });

  final int step;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onFinish;

  static const List<String> _titles = [
    'Home',
    'Schools',
    'Near Me',
    'Wheel',
    'Account',
  ];
  static const List<String> _descriptions = [
    'Discover featured schools, search, and read trending reviews.',
    'Browse all schools, search, and narrow results with filters.',
    'Explore the sample nearby-school view and distance list.',
    'Keep schools in your decision wheel and spin to choose one.',
    'Manage your profile, appearance, reviews, and saved schools.',
  ];

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Positioned.fill(
      child: Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: CustomPaint(painter: _SpotlightPainter(step: step)),
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 94,
              child: Material(
                color: p.surface,
                elevation: 12,
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _titles[step],
                              style: TextStyle(
                                color: p.text,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '${step + 1} of 5',
                            style: TextStyle(color: p.muted, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _descriptions[step],
                        style: TextStyle(color: p.muted, height: 1.35),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          ...List.generate(
                            5,
                            (i) => Container(
                              width: i == step ? 17 : 6,
                              height: 6,
                              margin: const EdgeInsets.only(right: 5),
                              decoration: BoxDecoration(
                                color: i == step ? p.primary : p.border,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: onFinish,
                            child: const Text('Got It'),
                          ),
                          if (step > 0)
                            TextButton(
                              onPressed: onBack,
                              child: const Text('Back'),
                            ),
                          ElevatedButton(
                            onPressed: step == 4 ? onFinish : onNext,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.navy,
                              foregroundColor: Colors.white,
                            ),
                            child: Text(step == 4 ? 'Finish' : 'Next'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// _SpotlightPainter groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _SpotlightPainter extends CustomPainter {
  const _SpotlightPainter({required this.step});
  final int step;

  @override
  // Draws the custom visual elements on the canvas using the current size and animation state.
  void paint(Canvas canvas, Size size) {
    final double navHeight = 72;
    final double tabWidth = size.width / 5;
    final Rect target = Rect.fromLTWH(
      tabWidth * step + 4,
      size.height - navHeight - 4,
      tabWidth - 8,
      navHeight + 1,
    ).inflate(3);
    final Path shade = Path()..addRect(Offset.zero & size);
    final Path hole = Path()
      ..addRRect(RRect.fromRectAndRadius(target, const Radius.circular(12)));
    final Paint dim = Paint()..color = Colors.black.withAlpha(175);
    canvas.drawPath(Path.combine(PathOperation.difference, shade, hole), dim);
    final Paint outline = Paint()
      ..color = const Color(0xFFFFC52E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawRRect(
      RRect.fromRectAndRadius(target, const Radius.circular(12)),
      outline,
    );
    final Offset tip = Offset(target.center.dx, target.top - 4);
    final Path arrow = Path()
      ..moveTo(tip.dx - 9, tip.dy - 15)
      ..lineTo(tip.dx + 9, tip.dy - 15)
      ..lineTo(tip.dx, tip.dy - 2)
      ..close();
    canvas.drawPath(arrow, Paint()..color = const Color(0xFFFFC52E));
  }

  @override
  // Tells Flutter whether changes to the painter’s inputs require another paint pass.
  bool shouldRepaint(_SpotlightPainter oldDelegate) => oldDelegate.step != step;
}
