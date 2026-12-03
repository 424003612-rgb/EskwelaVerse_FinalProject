// File overview: Screens/Saved Schools Screen. This file contains the UI or logic for this part of EskwelaVerse.

import 'package:material_ui/material_ui.dart';

import '../data/schools_data.dart';
import '../models/school.dart';
import '../routes/app_routes.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/school_widgets.dart';

/// Account > Saved Schools: a list of every school the user saved.
///
/// Like School Details, tapping a bottom-nav tab closes this screen and
/// returns the tab number (int) so MainShell can switch to it.
class SavedSchoolsScreen extends StatelessWidget {
  const SavedSchoolsScreen({super.key});

  // Opens school details and applies a returned bottom-navigation index when one is selected.
  Future<void> _openSchool(BuildContext context, School school) async {
    final Object? result = await Navigator.pushNamed(
      context,
      AppRoutes.schoolDetails,
      arguments: school,
    );
    // A tab was tapped inside School Details: pass it on to MainShell.
    if (result is int && context.mounted) {
      Navigator.pop(context, result);
    }
  }

  // Clears the list after a confirmation dialog and updates the screen.
  Future<void> _clearAll(BuildContext context) async {
    final bool ok = await showConfirmDialog(
      context,
      title: 'Clear saved schools?',
      message: 'All schools will be removed from your saved list.',
      confirmLabel: 'Clear All',
    );
    if (ok && context.mounted) {
      AppScope.read(context).clearSaved();
    }
  }

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final AppState state = AppScope.of(context);

    final List<School> schools = state.savedSchoolIds
        .map(schoolById)
        .whereType<School>()
        .toList();

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back, color: p.primary),
                    tooltip: 'Back',
                  ),
                  const Icon(
                    Icons.bookmark_border_rounded,
                    color: AppColors.amber,
                    size: 26,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Saved Schools',
                      style: TextStyle(
                        color: p.text,
                        fontSize: 19,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (schools.isNotEmpty)
                    IconButton(
                      onPressed: () => _clearAll(context),
                      icon: const Icon(
                        Icons.bookmark_remove_outlined,
                        color: AppColors.red,
                      ),
                      tooltip: 'Clear all',
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 12),
              child: Text(
                schools.length == 1
                    ? '1 school saved'
                    : '${schools.length} schools saved',
                style: TextStyle(color: p.muted, fontSize: 14),
              ),
            ),
            Expanded(
              child: schools.isEmpty
                  ? _EmptySaved(p: p)
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                      itemCount: schools.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 16),
                      itemBuilder: (BuildContext context, int index) {
                        final School school = schools[index];
                        return SizedBox(
                          height: 345,
                          child: FeaturedCard(
                            school: school,
                            onView: () => _openSchool(context, school),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 4, // Account stays highlighted
        onTap: (int index) => Navigator.pop(context, index),
      ),
    );
  }
}

// _EmptySaved groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _EmptySaved extends StatelessWidget {
  const _EmptySaved({required this.p});

  final AppPalette p;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bookmark_border_rounded, size: 64, color: p.muted),
            const SizedBox(height: 16),
            Text(
              'No saved schools yet',
              style: TextStyle(
                color: p.text,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Open a school and tap "Save" to keep it here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: p.muted, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
