// File overview: Screens/Main Shell. This file contains the UI or logic for this part of EskwelaVerse.

import 'package:material_ui/material_ui.dart';

import '../models/school.dart';
import '../routes/app_routes.dart';
import '../state/app_state.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/onboarding_overlays.dart';
import 'home_tab.dart';
import 'schools_tab.dart';
import 'near_me_tab.dart';
import 'wheel_tab.dart';
import 'account_tab.dart';

/// Main screen with the five primary EskwelaVerse tabs.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  // Creates the mutable State object used to manage this widget’s interactive UI.
  State<MainShell> createState() => _MainShellState();
}

// _MainShellState groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _MainShellState extends State<MainShell> {
  int _index = 0;
  int? _tourStep;
  bool _onboardingStarted = false;

  String _schoolsQuery = '';
  int _schoolsQueryVersion = 0;

  @override
  // Initializes screen-only state and controllers when this widget state is first created.
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startOnboarding());
  }

  // Starts the navigation tour and prepares its first step for the current session.
  Future<void> _startOnboarding() async {
    if (!mounted || _onboardingStarted) return;
    _onboardingStarted = true;
    final AppState state = AppScope.read(context);
    if (state.isGuest) {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const GuestModeDialog(),
      );
    }
    if (!mounted) return;
    setState(() => _tourStep = 0);
  }

  // Closes the onboarding spotlight and returns to normal app navigation.
  void _finishTour() => setState(() => _tourStep = null);

  // Updates the current step in the bottom-navigation onboarding tour.
  void _changeTourStep(int next) {
    setState(() {
      _tourStep = next;
      _index = next;
    });
  }

  // Opens school details and applies a returned bottom-navigation index when one is selected.
  Future<void> _openSchool(School school) async {
    final Object? result = await Navigator.pushNamed(
      context,
      AppRoutes.schoolDetails,
      arguments: school,
    );
    if (result is int && mounted) setState(() => _index = result);
  }

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          body: IndexedStack(
            index: _index,
            children: [
              HomeTab(
                onOpenSchool: _openSchool,
                onOpenAccount: () => setState(() => _index = 4),
                onSearch: (query) => setState(() {
                  _schoolsQuery = query;
                  _schoolsQueryVersion++;
                  _index = 1;
                }),
              ),
              SchoolsTab(
                searchText: _schoolsQuery,
                searchVersion: _schoolsQueryVersion,
                onOpenSchool: _openSchool,
              ),
              NearMeTab(onOpenSchool: _openSchool),
              WheelTab(
                onOpenSchool: _openSchool,
                onBrowseSchools: () => setState(() => _index = 1),
              ),
              const AccountTab(),
            ],
          ),
          bottomNavigationBar: AppBottomNav(
            currentIndex: _index,
            onTap: (value) {
              if (_tourStep != null) return;
              setState(() => _index = value);
            },
          ),
        ),
        if (_tourStep != null)
          BottomNavTour(
            step: _tourStep!,
            onBack: () => _changeTourStep((_tourStep! - 1).clamp(0, 4).toInt()),
            onNext: () => _changeTourStep((_tourStep! + 1).clamp(0, 4).toInt()),
            onFinish: _finishTour,
          ),
      ],
    );
  }
}
