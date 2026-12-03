// File overview: Main. This file contains the UI or logic for this part of EskwelaVerse.

import 'package:material_ui/material_ui.dart';

import 'routes/app_router.dart';
import 'routes/app_routes.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';

// Starts Flutter and wraps the application in AppScope so screens can access shared app state.
void main() => runApp(AppScope(state: AppState(), child: const EskwelaApp()));

// EskwelaApp groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class EskwelaApp extends StatelessWidget {
  const EskwelaApp({super.key});

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    // Rebuilds when the theme mode changes (Appearance screen, later phase).
    final AppState state = AppScope.of(context);

    return MaterialApp(
      title: 'EskwelaVerse',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: state.themeMode,
      initialRoute: AppRoutes.welcome,
      onGenerateRoute: AppRouter.onGenerateRoute,
      builder: (context, child) => PhoneViewport(child: child!),
    );
  }
}
