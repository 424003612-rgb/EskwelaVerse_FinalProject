// File overview: Screens/Appearance Screen. This file contains the UI or logic for this part of EskwelaVerse.

import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';

// AppearanceScreen groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final AppState state = AppScope.of(context);
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back, color: p.text),
        ),
        title: Text(
          'Appearance',
          style: TextStyle(color: p.text, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Theme',
                  style: TextStyle(
                    color: p.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                _ThemeChoice(
                  title: 'Use Device Theme',
                  subtitle: 'Follow your device appearance setting',
                  value: ThemeMode.system,
                  groupValue: state.themeMode,
                  onChanged: state.setThemeMode,
                  palette: p,
                ),
                _ThemeChoice(
                  title: 'Light Theme (Default)',
                  subtitle: 'A bright, clean appearance',
                  value: ThemeMode.light,
                  groupValue: state.themeMode,
                  onChanged: state.setThemeMode,
                  palette: p,
                ),
                _ThemeChoice(
                  title: 'Dark Theme',
                  subtitle: 'A darker appearance for low-light settings',
                  value: ThemeMode.dark,
                  groupValue: state.themeMode,
                  onChanged: state.setThemeMode,
                  palette: p,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Theme Preview',
                  style: TextStyle(
                    color: p.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your selected appearance is applied throughout EskwelaVerse.',
                  style: TextStyle(color: p.muted, fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.background,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: p.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          gradient: AppColors.headerGradient,
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                        child: const Icon(
                          Icons.school_rounded,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'EskwelaVerse',
                              style: TextStyle(
                                color: p.text,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Discover your next school',
                              style: TextStyle(color: p.muted, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.check_circle, color: AppColors.teal),
                    ],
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

// _ThemeChoice groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    required this.palette,
  });

  final String title;
  final String subtitle;
  final ThemeMode value;
  final ThemeMode groupValue;
  final ValueChanged<ThemeMode> onChanged;
  final AppPalette palette;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    return RadioListTile<ThemeMode>(
      value: value,
      groupValue: groupValue,
      onChanged: (next) {
        if (next != null) onChanged(next);
      },
      contentPadding: EdgeInsets.zero,
      activeColor: palette.primary,
      title: Text(
        title,
        style: TextStyle(
          color: palette.text,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: palette.muted, fontSize: 11),
      ),
    );
  }
}
