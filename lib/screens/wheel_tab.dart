// File overview: Screens/Wheel Tab. This file contains the UI or logic for this part of EskwelaVerse.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/schools_data.dart';
import '../models/school.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/confetti_burst.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/school_widgets.dart';

const double _twoPi = math.pi * 2;

/// Colors of the wheel slices (repeat when there are more schools).
const List<Color> _sliceColors = [
  Color(0xFF1E40AF), // blue
  Color(0xFF059669), // green
  Color(0xFFF59E0B), // amber
  Color(0xFF7C3AED), // purple
  Color(0xFFDB2777), // pink
  Color(0xFF0EA5E9), // sky
  Color(0xFFEF4444), // red
  Color(0xFF14B8A6), // teal
];

// Returns a slice color while avoiding an adjacent visual clash for the final slice.
Color _sliceColor(int index, int count) {
  // Avoid the last slice having the same color as the first one.
  if (count > 1 && index == count - 1 && index % _sliceColors.length == 0) {
    return const Color(0xFF64748B);
  }
  return _sliceColors[index % _sliceColors.length];
}

/// Wheel tab: pick schools in "Add Wheel", then spin to get a random one.
class WheelTab extends StatefulWidget {
  const WheelTab({
    super.key,
    required this.onOpenSchool,
    required this.onBrowseSchools,
  });

  final ValueChanged<School> onOpenSchool;
  final VoidCallback onBrowseSchools;

  @override
  // Creates the mutable State object used to manage this widget’s interactive UI.
  State<WheelTab> createState() => _WheelTabState();
}

// _WheelTabState groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _WheelTabState extends State<WheelTab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin;
  final math.Random _random = math.Random();
  final GlobalKey _resultKey = GlobalKey();

  double _startAngle = 0; // rotation (radians) when the spin began
  double _delta = 0; // how far this spin turns the wheel
  bool _spinning = false;
  School? _pendingWinner; // chosen at the start of the spin
  School? _winner; // shown after the spin ends
  int _spinCount = 0; // new key = confetti plays again

  @override
  // Initializes screen-only state and controllers when this widget state is first created.
  void initState() {
    super.initState();
    _spin =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 4200),
        )..addStatusListener((AnimationStatus status) {
          if (status == AnimationStatus.completed) {
            _finishSpin();
          }
        });
  }

  @override
  // Releases controllers or animation resources when this widget is removed.
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  /// Current rotation of the wheel (ease-out: fast first, slow at the end).
  double get _angle =>
      _startAngle + _delta * Curves.easeOutCubic.transform(_spin.value);

  // Chooses a winner and animates the wheel to land on the selected school’s slice.
  void _startSpin(List<School> schools) {
    if (_spinning || schools.length < 2) {
      return;
    }
    final int count = schools.length;
    final double step = _twoPi / count;

    // Pick the winner first, then turn the wheel so that slice stops
    // under the red pointer (a little off-center so it feels natural).
    final int winnerIndex = _random.nextInt(count);
    final double jitter = (_random.nextDouble() - 0.5) * step * 0.7;
    final double target = (-((winnerIndex + 0.5) * step + jitter)) % _twoPi;
    final double current = _startAngle % _twoPi;
    final double delta = (target - current) % _twoPi + _twoPi * 5;

    setState(() {
      _winner = null;
      _spinning = true;
      _pendingWinner = schools[winnerIndex];
      _startAngle = current;
      _delta = delta;
    });
    _spin.forward(from: 0);
  }

  // Ends the animation, stores the winning school in the local screen state and updates the result.
  void _finishSpin() {
    if (!mounted) {
      return;
    }
    setState(() {
      _startAngle = (_startAngle + _delta) % _twoPi;
      _delta = 0;
      _spinning = false;
      _winner = _pendingWinner;
      _spinCount++;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? target = _resultKey.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOut,
          alignment: 0.35,
        );
      }
    });
  }

  // Clears the list after a confirmation dialog and updates the screen.
  Future<void> _clearAll() async {
    if (_spinning) {
      return;
    }
    final bool ok = await showConfirmDialog(
      context,
      title: 'Clear the wheel?',
      message: 'All schools will be removed from the wheel.',
      confirmLabel: 'Clear All',
    );
    if (ok && mounted) {
      AppScope.read(context).clearWheel();
    }
  }

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final AppState state = AppScope.of(context);

    final List<School> schools = state.wheelSchoolIds
        .map(schoolById)
        .whereType<School>()
        .toList();

    // Hide an old result if that school was removed from the wheel.
    final School? winner =
        (_winner != null && schools.any((School s) => s.id == _winner!.id))
        ? _winner
        : null;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.album_outlined, color: p.primary, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Spin the Wheel',
                    style: TextStyle(
                      color: p.text,
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (schools.isNotEmpty)
                  TextButton.icon(
                    onPressed: _spinning ? null : _clearAll,
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppColors.red,
                      size: 20,
                    ),
                    label: const Text(
                      'Clear All',
                      style: TextStyle(color: AppColors.red, fontSize: 14),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              schools.length == 1
                  ? '1 school in wheel'
                  : '${schools.length} schools in wheel',
              style: TextStyle(color: p.muted, fontSize: 15),
            ),
            const SizedBox(height: 18),
            if (schools.isEmpty)
              _EmptyWheel(
                isGuest: state.currentUser == null,
                onBrowse: widget.onBrowseSchools,
              )
            else ...[
              Center(child: _buildWheel(schools)),
              const SizedBox(height: 22),
              Center(
                child: ElevatedButton.icon(
                  onPressed: (_spinning || schools.length < 2)
                      ? null
                      : () => _startSpin(schools),
                  icon: const Icon(Icons.play_arrow_outlined, size: 28),
                  label: const Text('SPIN'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: p.button,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: p.field,
                    disabledForegroundColor: p.muted,
                    elevation: 6,
                    shadowColor: const Color(0x55000000),
                    minimumSize: const Size(160, 60),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 18,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              if (schools.length < 2) ...[
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    'Add at least 2 schools to spin the wheel.',
                    style: TextStyle(color: p.muted, fontSize: 13.5),
                  ),
                ),
              ],
              if (winner != null) _buildResult(winner),
              const SizedBox(height: 20),
              _buildList(p, schools),
            ],
          ],
        ),
      ),
    );
  }

  /// The pie wheel (rotates) with the red pointer fixed on top.
  Widget _buildWheel(List<School> schools) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double size = math.min(constraints.maxWidth, 340.0);

        return SizedBox(
          width: size,
          height: size + 16,
          child: Stack(
            children: [
              Positioned(
                top: 16,
                left: 0,
                child: AnimatedBuilder(
                  animation: _spin,
                  builder: (BuildContext context, Widget? child) {
                    final double angle = _angle;
                    return Transform.rotate(
                      angle: angle,
                      child: _WheelFace(
                        schools: schools,
                        size: size,
                        counterAngle: -angle, // keeps logos upright
                      ),
                    );
                  },
                ),
              ),
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Center(child: _Pointer()),
              ),
            ],
          ),
        );
      },
    );
  }

  // Shows the selected school after the animation finishes.
  Widget _buildResult(School winner) {
    return Container(
      key: _resultKey,
      width: double.infinity,
      margin: const EdgeInsets.only(top: 22),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [AppColors.navy, AppColors.teal],
        ),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
            child: Column(
              children: [
                const Text(
                  'You got:',
                  style: TextStyle(color: Colors.white, fontSize: 15),
                ),
                const SizedBox(height: 12),
                SchoolAvatar(school: winner, size: 100),
                const SizedBox(height: 14),
                Text(
                  winner.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  winner.location,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => widget.onOpenSchool(winner),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.navy,
                    elevation: 0,
                    minimumSize: const Size(150, 46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(fontSize: 15),
                  ),
                  child: const Text('View School'),
                ),
              ],
            ),
          ),
          Positioned.fill(child: ConfettiBurst(key: ValueKey<int>(_spinCount))),
        ],
      ),
    );
  }

  // Lists schools currently added to the wheel and provides remove controls.
  Widget _buildList(AppPalette p, List<School> schools) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Schools in Wheel',
            style: TextStyle(
              color: p.text,
              fontSize: 17,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          for (final School school in schools)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
              decoration: BoxDecoration(
                color: p.field,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          school.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.text,
                            fontSize: 15,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          school.location,
                          style: TextStyle(color: p.muted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _spinning
                        ? null
                        : () =>
                              AppScope.read(context).removeFromWheel(school.id),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppColors.red,
                      size: 22,
                    ),
                    tooltip: 'Remove from wheel',
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The colored slices plus one round logo per slice.
class _WheelFace extends StatelessWidget {
  const _WheelFace({
    required this.schools,
    required this.size,
    required this.counterAngle,
  });

  final List<School> schools;
  final double size;
  final double counterAngle;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final int count = schools.length;
    final double step = _twoPi / count;
    final double radius = size / 2;
    final double logoRadius = radius * 0.66;
    final double logoSize = (_twoPi * logoRadius / count * 0.8)
        .clamp(26.0, 48.0)
        .toDouble();

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          CustomPaint(size: Size(size, size), painter: _WheelPainter(count)),
          for (int i = 0; i < count; i++)
            Positioned(
              left:
                  radius +
                  logoRadius * math.cos(-math.pi / 2 + (i + 0.5) * step) -
                  logoSize / 2,
              top:
                  radius +
                  logoRadius * math.sin(-math.pi / 2 + (i + 0.5) * step) -
                  logoSize / 2,
              child: Transform.rotate(
                angle: counterAngle,
                child: SchoolAvatar(school: schools[i], size: logoSize),
              ),
            ),
        ],
      ),
    );
  }
}

// _WheelPainter groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _WheelPainter extends CustomPainter {
  _WheelPainter(this.count);

  final int count;

  @override
  // Draws the custom visual elements on the canvas using the current size and animation state.
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = size.width / 2;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    final double step = _twoPi / count;

    // Slice 0 starts at the top (under the pointer) and goes clockwise.
    for (int i = 0; i < count; i++) {
      final Paint fill = Paint()
        ..style = PaintingStyle.fill
        ..color = _sliceColor(i, count);
      canvas.drawArc(rect, -math.pi / 2 + i * step, step, true, fill);
    }

    // White lines between slices.
    if (count > 1) {
      final Paint line = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.white;
      for (int i = 0; i < count; i++) {
        final double a = -math.pi / 2 + i * step;
        canvas.drawLine(
          center,
          Offset(
            center.dx + radius * math.cos(a),
            center.dy + radius * math.sin(a),
          ),
          line,
        );
      }
    }
  }

  @override
  // Tells Flutter whether changes to the painter’s inputs require another paint pass.
  bool shouldRepaint(_WheelPainter oldDelegate) => oldDelegate.count != count;
}

/// Red triangle pointing down at the wheel.
class _Pointer extends StatelessWidget {
  const _Pointer();

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    return const CustomPaint(size: Size(32, 30), painter: _PointerPainter());
  }
}

// _PointerPainter groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _PointerPainter extends CustomPainter {
  const _PointerPainter();

  @override
  // Draws the custom visual elements on the canvas using the current size and animation state.
  void paint(Canvas canvas, Size size) {
    final Path path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawShadow(path, const Color(0xFF000000), 3, true);
    canvas.drawPath(path, Paint()..color = AppColors.red);
  }

  @override
  // Tells Flutter whether changes to the painter’s inputs require another paint pass.
  bool shouldRepaint(_PointerPainter oldDelegate) => false;
}

// _EmptyWheel groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _EmptyWheel extends StatelessWidget {
  const _EmptyWheel({required this.isGuest, required this.onBrowse});

  final bool isGuest;
  final VoidCallback onBrowse;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.album_outlined, size: 64, color: p.muted),
            const SizedBox(height: 16),
            Text(
              'Your wheel is empty',
              style: TextStyle(
                color: p.text,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isGuest
                  ? 'Sign in, then open a school and tap\n"Add Wheel" to build your wheel.'
                  : 'Open a school and tap "Add Wheel"\nto put it on the wheel.',
              textAlign: TextAlign.center,
              style: TextStyle(color: p.muted, fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onBrowse,
              style: ElevatedButton.styleFrom(
                backgroundColor: p.button,
                foregroundColor: Colors.white,
                elevation: 0,
                minimumSize: const Size(0, 46),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Browse Schools'),
            ),
          ],
        ),
      ),
    );
  }
}
