// File overview: Screens/Near Me Tab. This file contains the UI or logic for this part of EskwelaVerse.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/schools_data.dart';
import '../models/school.dart';
import '../theme/app_theme.dart';
import '../widgets/school_widgets.dart';

/// Phase 5: nearby-school discovery using sample distances and a stylized map.
/// No device location is requested or read in this phase.
class NearMeTab extends StatefulWidget {
  const NearMeTab({super.key, required this.onOpenSchool});

  final ValueChanged<School> onOpenSchool;

  @override
  // Creates the mutable State object used to manage this widget’s interactive UI.
  State<NearMeTab> createState() => _NearMeTabState();
}

// _NearMeTabState groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _NearMeTabState extends State<NearMeTab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _radarController;
  bool _scanning = false;
  bool _hasResults = false;
  bool _permissionDenied = false;

  // Illustrative distances for the three highlighted Manila schools, not GPS measurements.
  static const Map<String, double> _sampleDistances = {
    'tup-manila': 2.3,
    'pup-main': 1.2,
    'plm': 1.8,
    'ntc': 2.1,
    'ust': 3.4,
    'feu': 2.8,
    'mapua': 3.0,
    'dlsu': 4.2,
    'up-diliman': 0.5,
    'ateneo': 2.7,
    'qcu': 3.6,
    'miriam': 4.1,
    'tip': 2.4,
    'rtu': 5.2,
    'umak': 6.0,
  };

  List<School> get _nearbySchools => const [
    'plm',
    'mapua',
    'tup-manila',
  ].map((id) => schoolById(id)).whereType<School>().toList();

  @override
  // Initializes screen-only state and controllers when this widget state is first created.
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  // Releases controllers or animation resources when this widget is removed.
  void dispose() {
    _radarController.dispose();
    super.dispose();
  }

  // Shows the permission-style prompt and runs the illustrative scan sequence if allowed.
  Future<void> _startScan() async {
    setState(() {
      _permissionDenied = false;
    });
    final String? choice = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => const _LocationPermissionDialog(),
    );
    if (!mounted) return;
    if (choice == null || choice == 'denied') {
      setState(() {
        _permissionDenied = true;
        _hasResults = false;
      });
      return;
    }

    setState(() {
      _scanning = true;
      _hasResults = false;
      _permissionDenied = false;
    });
    await Future<void>.delayed(const Duration(milliseconds: 2600));
    if (!mounted) return;
    setState(() {
      _scanning = false;
      _hasResults = true;
    });
  }

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;

    return SafeArea(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: _scanning
            ? _buildScanning(p)
            : _hasResults
            ? _buildResults(p)
            : _buildIntro(p),
      ),
    );
  }

  // Displays the introductory Near Me screen and the action to begin a scan.
  Widget _buildIntro(AppPalette p) {
    return Padding(
      key: const ValueKey('intro'),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.location_on_outlined, color: p.primary, size: 22),
              const SizedBox(width: 8),
              Text(
                'Schools Near Me',
                style: TextStyle(
                  color: p.text,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            'Find schools closest to your location',
            style: TextStyle(color: p.muted, fontSize: 14),
          ),
          const Spacer(),
          Center(
            child: Container(
              width: 146,
              height: 146,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.navy, AppColors.teal],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x3314B8A6),
                    blurRadius: 24,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.near_me_rounded,
                color: Colors.white,
                size: 66,
              ),
            ),
          ),
          const SizedBox(height: 30),
          Center(
            child: Text(
              'Discover Nearby Schools',
              style: TextStyle(
                color: p.text,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Tap the button below to scan for schools in your area',
            textAlign: TextAlign.center,
            style: TextStyle(color: p.muted, fontSize: 14, height: 1.45),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: _startScan,
              icon: const Icon(Icons.radar_rounded),
              label: const Text('Scan Nearest Schools'),
              style: ElevatedButton.styleFrom(
                backgroundColor: p.button,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          if (_permissionDenied) ...[
            const SizedBox(height: 18),
            _DeniedNotice(onRetry: _startScan),
          ],
          const Spacer(),
        ],
      ),
    );
  }

  // Displays the animated radar while the sample nearby-school scan is in progress.
  Widget _buildScanning(AppPalette p) {
    return Center(
      key: const ValueKey('scanning'),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 270,
              height: 270,
              child: AnimatedBuilder(
                animation: _radarController,
                builder: (context, child) => CustomPaint(
                  painter: _RadarPainter(
                    progress: _radarController.value,
                    palette: p,
                  ),
                  child: child,
                ),
                child: const Center(
                  child: Icon(Icons.circle, size: 18, color: AppColors.teal),
                ),
              ),
            ),
            const SizedBox(height: 30),
            Text(
              'Scanning...',
              style: TextStyle(
                color: p.text,
                fontSize: 19,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Finding schools near your location',
              textAlign: TextAlign.center,
              style: TextStyle(color: p.muted, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  // Shows the illustrative map and sample nearby schools after the scan.
  Widget _buildResults(AppPalette p) {
    final List<School> schools = _nearbySchools;
    return SingleChildScrollView(
      key: const ValueKey('results'),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.location_on_outlined, color: p.primary, size: 22),
              const SizedBox(width: 8),
              Text(
                'Schools Near Me',
                style: TextStyle(
                  color: p.text,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            'Three highlighted schools · map positions follow your Google Maps reference',
            style: TextStyle(color: p.muted, fontSize: 12),
          ),
          const SizedBox(height: 18),
          _NearbyMap(schools: schools),
          const SizedBox(height: 22),
          Row(
            children: [
              const Icon(
                Icons.near_me_outlined,
                color: AppColors.teal,
                size: 21,
              ),
              const SizedBox(width: 8),
              Text(
                'Nearby Schools',
                style: TextStyle(
                  color: p.text,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '${schools.length} found',
                style: TextStyle(color: p.muted, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...schools.map(
            (school) => _NearbySchoolTile(
              school: school,
              distance: _sampleDistances[school.id] ?? 0,
              onView: () => widget.onOpenSchool(school),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _startScan,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Scan Again'),
            style: OutlinedButton.styleFrom(
              foregroundColor: p.primary,
              minimumSize: const Size(double.infinity, 46),
              side: BorderSide(color: p.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// _LocationPermissionDialog groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _LocationPermissionDialog extends StatelessWidget {
  const _LocationPermissionDialog();

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Dialog(
      backgroundColor: p.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.navy, AppColors.teal],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: const BoxDecoration(
                    color: Color(0x33FFFFFF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.location_on_outlined,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Allow Location Access',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'EskwelaVerse would like to access your location to find nearby schools',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xEEFFFFFF),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
            child: Column(
              children: [
                _PermissionButton(
                  label: 'While Using This App',
                  color: AppColors.navy,
                  onTap: () => Navigator.pop(context, 'while_using'),
                ),
                const SizedBox(height: 10),
                _PermissionButton(
                  label: 'Only This Time',
                  color: AppColors.teal,
                  onTap: () => Navigator.pop(context, 'once'),
                ),
                const SizedBox(height: 10),
                _PermissionButton(
                  label: "Don't Allow",
                  color: p.field,
                  foreground: p.text,
                  onTap: () => Navigator.pop(context, 'denied'),
                ),
                const SizedBox(height: 14),
                Text(
                  'Your location will only be used to show nearby schools and will not be stored or shared',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.muted, fontSize: 11, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// _PermissionButton groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _PermissionButton extends StatelessWidget {
  const _PermissionButton({
    required this.label,
    required this.color,
    required this.onTap,
    this.foreground = Colors.white,
  });

  final String label;
  final Color color;
  final Color foreground;
  final VoidCallback onTap;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 48,
    child: ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: foreground,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(label),
    ),
  );
}

// _DeniedNotice groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _DeniedNotice extends StatelessWidget {
  const _DeniedNotice({required this.onRetry});
  final VoidCallback onRetry;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          Icon(Icons.location_off_outlined, color: p.muted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Location access was not allowed. You can try again to view nearby schools.',
              style: TextStyle(color: p.muted, fontSize: 12, height: 1.35),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

// _RadarPainter groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _RadarPainter extends CustomPainter {
  const _RadarPainter({required this.progress, required this.palette});
  final double progress;
  final AppPalette palette;

  @override
  // Draws the custom visual elements on the canvas using the current size and animation state.
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = math.min(size.width, size.height) * 0.42;
    final Paint ring = Paint()
      ..color = palette.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (int i = 1; i <= 3; i++) {
      canvas.drawCircle(center, radius * i / 3, ring);
    }
    final double angle = progress * math.pi * 2 - math.pi / 2;
    final Paint sweep = Paint()
      ..shader = SweepGradient(
        startAngle: angle - 0.65,
        endAngle: angle,
        colors: [
          AppColors.teal.withValues(alpha: 0),
          AppColors.navy.withValues(alpha: 0.85),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      angle - 0.65,
      0.65,
      true,
      sweep,
    );
    final Paint line = Paint()
      ..color = AppColors.navy
      ..strokeWidth = 2.5;
    canvas.drawLine(
      center,
      center + Offset(math.cos(angle), math.sin(angle)) * radius,
      line,
    );
    final Paint blip = Paint()..color = AppColors.amber;
    for (final Offset point in [
      Offset(center.dx - radius * 0.55, center.dy - radius * 0.20),
      Offset(center.dx + radius * 0.48, center.dy + radius * 0.52),
      Offset(center.dx + radius * 0.42, center.dy - radius * 0.72),
    ]) {
      canvas.drawCircle(point, 5.5, blip);
    }
    canvas.drawCircle(center, 7, Paint()..color = AppColors.teal);
  }

  @override
  // Tells Flutter whether changes to the painter’s inputs require another paint pass.
  bool shouldRepaint(covariant _RadarPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.palette != palette;
}

// _NearbyMap groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _NearbyMap extends StatefulWidget {
  const _NearbyMap({required this.schools});
  final List<School> schools;

  @override
  // Creates the mutable State object used to manage this widget’s interactive UI.
  State<_NearbyMap> createState() => _NearbyMapState();
}

// _NearbyMapState groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _NearbyMapState extends State<_NearbyMap> {
  String? _selectedSchoolId;

  // Changes the selected map marker so its school information can be highlighted.
  void _selectSchool(String schoolId) {
    setState(() {
      // Selecting another pin closes the previous popup. Tapping the same
      // pin again closes its popup.
      _selectedSchoolId = _selectedSchoolId == schoolId ? null : schoolId;
    });
  }

  // Relative marker centers copied from the Google Maps reference:
  // Mapua (upper-left), PLM (lower-left), TUP (right side).
  static const Map<String, Offset> _markerPositions = {
    'mapua': Offset(0.285, 0.206),
    'plm': Offset(0.143, 0.524),
    'tup-manila': Offset(0.807, 0.524),
  };

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return LayoutBuilder(
      builder: (context, constraints) {
        final double mapWidth = constraints.maxWidth;
        const double mapHeight = 300;
        final double userX = mapWidth * 0.50;
        const double userY = mapHeight * 0.76;
        return Container(
          height: mapHeight,
          decoration: BoxDecoration(
            color: const Color(0xFFE9EDF0),
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: Color(0x18000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/nearby_map_illustration.png',
                fit: BoxFit.fill,
                errorBuilder: (_, _, _) =>
                    CustomPaint(painter: _StreetMapPainter(palette: p)),
              ),
              // This is a clearly visible illustrative "You" marker. The
              // current Near Me flow uses sample distances and does not read
              // the device's live GPS location.
              Positioned(
                left: userX - 15,
                top: userY - 15,
                child: const _UserLocationMarker(),
              ),
              ...widget.schools.map((school) {
                final Offset normalized =
                    _markerPositions[school.id] ?? const Offset(0.5, 0.5);
                final double x = normalized.dx * mapWidth;
                final double y = normalized.dy * mapHeight;
                final double popupAbsoluteLeft = (x - 92)
                    .clamp(4.0, mapWidth - 188.0)
                    .toDouble();
                final bool popupBelow = normalized.dy < 0.30;
                return Positioned(
                  left: x - 25,
                  top: y - 25,
                  child: _SchoolRadarPin(
                    school: school,
                    selected: _selectedSchoolId == school.id,
                    onTap: () => _selectSchool(school.id),
                    popupLeft: popupAbsoluteLeft - (x - 25),
                    popupBelow: popupBelow,
                  ),
                );
              }),
              Positioned(
                left: 10,
                bottom: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, color: AppColors.teal, size: 9),
                      SizedBox(width: 5),
                      Text(
                        'You',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF233755),
                        ),
                      ),
                      SizedBox(width: 10),
                      Icon(Icons.circle, color: AppColors.navy, size: 9),
                      SizedBox(width: 5),
                      Text(
                        '3 schools',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF233755),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// _UserLocationMarker groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _UserLocationMarker extends StatefulWidget {
  const _UserLocationMarker();

  @override
  // Creates the mutable State object used to manage this widget’s interactive UI.
  State<_UserLocationMarker> createState() => _UserLocationMarkerState();
}

// _UserLocationMarkerState groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _UserLocationMarkerState extends State<_UserLocationMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  // Initializes screen-only state and controllers when this widget state is first created.
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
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
    return SizedBox(
      width: 30,
      height: 30,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final double progress = _controller.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 18 + progress * 12,
                height: 18 + progress * 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.teal.withValues(
                    alpha: (1 - progress) * 0.22,
                  ),
                  border: Border.all(
                    color: AppColors.teal.withValues(
                      alpha: (1 - progress) * 0.8,
                    ),
                    width: 1.5,
                  ),
                ),
              ),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.teal,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x55000000),
                      blurRadius: 5,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// _SchoolRadarPin groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _SchoolRadarPin extends StatefulWidget {
  const _SchoolRadarPin({
    required this.school,
    required this.popupLeft,
    required this.popupBelow,
    required this.selected,
    required this.onTap,
  });

  final School school;
  final double popupLeft;
  final bool popupBelow;
  final bool selected;
  final VoidCallback onTap;

  @override
  // Creates the mutable State object used to manage this widget’s interactive UI.
  State<_SchoolRadarPin> createState() => _SchoolRadarPinState();
}

// _SchoolRadarPinState groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _SchoolRadarPinState extends State<_SchoolRadarPin>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  // Initializes screen-only state and controllers when this widget state is first created.
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    )..repeat();
  }

  @override
  // Releases controllers or animation resources when this widget is removed.
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    return SizedBox(
      width: 50,
      height: 50,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, _) {
              final double progress = _pulseController.value;
              return Stack(
                alignment: Alignment.center,
                children: [
                  _pulseRing(progress),
                  _pulseRing((progress + 0.5) % 1),
                ],
              );
            },
          ),
          Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: widget.onTap,
              child: Container(
                width: 46,
                height: 46,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.navy, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x55000000),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipOval(child: SchoolLogo(school: widget.school)),
              ),
            ),
          ),
          if (widget.selected)
            Positioned(
              left: widget.popupLeft,
              top: widget.popupBelow ? 52 : null,
              bottom: widget.popupBelow ? null : 55,
              child: IgnorePointer(
                child: Container(
                  width: 184,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF17283F),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x44000000),
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    widget.school.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Builds one radar pulse ring whose size and opacity are controlled by animation progress.
  Widget _pulseRing(double progress) {
    final double diameter = 48 + (progress * 54);
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.teal.withValues(alpha: (1 - progress) * 0.72),
          width: 2,
        ),
      ),
    );
  }
}

// _StreetMapPainter groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _StreetMapPainter extends CustomPainter {
  const _StreetMapPainter({required this.palette});
  final AppPalette palette;

  @override
  // Draws the custom visual elements on the canvas using the current size and animation state.
  void paint(Canvas canvas, Size size) {
    final Paint road = Paint()
      ..color = palette.surface
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final Paint thinRoad = Paint()
      ..color = palette.background
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;
    final paths = <Path>[
      Path()
        ..moveTo(-10, size.height * .22)
        ..lineTo(size.width * .35, size.height * .42)
        ..lineTo(size.width * .62, size.height * .30)
        ..lineTo(size.width + 10, size.height * .55),
      Path()
        ..moveTo(size.width * .08, -10)
        ..lineTo(size.width * .30, size.height * .38)
        ..lineTo(size.width * .16, size.height + 10),
      Path()
        ..moveTo(size.width * .72, -10)
        ..lineTo(size.width * .55, size.height * .48)
        ..lineTo(size.width * .90, size.height + 10),
      Path()
        ..moveTo(-10, size.height * .78)
        ..lineTo(size.width * .42, size.height * .62)
        ..lineTo(size.width + 10, size.height * .84),
      Path()
        ..moveTo(size.width * .42, -10)
        ..lineTo(size.width * .48, size.height * .35)
        ..lineTo(size.width * .35, size.height + 10),
    ];
    for (final path in paths) {
      canvas.drawPath(path, road);
      canvas.drawPath(path, thinRoad);
    }
    final Paint block = Paint()..color = palette.border;
    // Keep the fallback map clean: no decorative circle or rectangle
    // should appear beneath the school markers.
  }

  @override
  // Tells Flutter whether changes to the painter’s inputs require another paint pass.
  bool shouldRepaint(covariant _StreetMapPainter oldDelegate) =>
      oldDelegate.palette != palette;
}

// _NearbySchoolTile groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _NearbySchoolTile extends StatelessWidget {
  const _NearbySchoolTile({
    required this.school,
    required this.distance,
    required this.onView,
  });

  final School school;
  final double distance;
  final VoidCallback onView;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            height: 52,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SchoolLogo(school: school),
            ),
          ),
          const SizedBox(width: 11),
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
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${distance.toStringAsFixed(1)} km away',
                  style: const TextStyle(
                    color: AppColors.teal,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 36,
            child: ElevatedButton(
              onPressed: onView,
              style: ElevatedButton.styleFrom(
                backgroundColor: p.button,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('View', style: TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }
}
