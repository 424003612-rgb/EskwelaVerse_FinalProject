// File overview: Theme/App Theme. This file contains the UI or logic for this part of EskwelaVerse.

import 'package:material_ui/material_ui.dart';

/// Brand colors used in both themes.
class AppColors {
  AppColors._();

  // EskwelaVerse palette adapted from the official logo.
  // Legacy names remain to preserve existing screen references.
  static const Color navy = Color(0xFF233755);
  static const Color blue = Color(0xFF3B98B0);
  static const Color teal = Color(0xFF3B98B0);
  static const Color amber = Color(0xFFE6BD4E);
  static const Color orange = Color(0xFF95BB4A);
  static const Color red = Color(0xFFD43F41);
  static const Color mint = Color(0xFFB7D9C8);
  static const Color paleMint = Color(0xFFEAF4EF);

  /// Teal-to-navy gradient inspired by the book and path in the logo.
  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3B98B0), Color(0xFF233755)],
  );
}

/// Colors that change between the light and dark themes.
/// Read them with `context.palette`.
@immutable
// AppPalette groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.field,
    required this.text,
    required this.muted,
    required this.border,
    required this.primary,
    required this.button,
    required this.backdrop,
  });

  final Color background; // screen background
  final Color surface; // cards, sheets, inputs
  final Color field; // quiet buttons and chips
  final Color text; // main text
  final Color muted; // helper text and icons
  final Color border;
  final Color primary; // active icons and links
  final Color button; // main buttons
  final Color backdrop; // behind the phone-sized layout on wide windows

  static const AppPalette light = AppPalette(
    background: Color(0xFFF7FBF9),
    surface: Color(0xFFFFFFFF),
    field: Color(0xFFEAF4EF),
    text: Color(0xFF233755),
    muted: Color(0xFF667985),
    border: Color(0xFFC9DFD7),
    primary: AppColors.blue,
    button: AppColors.blue,
    backdrop: Color(0xFFE6F0EC),
  );

  static const AppPalette dark = AppPalette(
    background: Color(0xFF172433),
    surface: Color(0xFF233755),
    field: Color(0xFF30485F),
    text: Color(0xFFF6F8F5),
    muted: Color(0xFFB5C5C9),
    border: Color(0xFF456276),
    primary: Color(0xFF62B5C6),
    button: AppColors.blue,
    backdrop: Color(0xFF0D1823),
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? field,
    Color? text,
    Color? muted,
    Color? border,
    Color? primary,
    Color? button,
    Color? backdrop,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      field: field ?? this.field,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      border: border ?? this.border,
      primary: primary ?? this.primary,
      button: button ?? this.button,
      backdrop: backdrop ?? this.backdrop,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) {
      return this;
    }
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      field: Color.lerp(field, other.field, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      border: Color.lerp(border, other.border, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      button: Color.lerp(button, other.button, t)!,
      backdrop: Color.lerp(backdrop, other.backdrop, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}

// AppTheme groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(Brightness.light, AppPalette.light);
  static ThemeData get dark => _build(Brightness.dark, AppPalette.dark);

  static ThemeData _build(Brightness brightness, AppPalette p) {
    final TextTheme baseText = ThemeData(
      useMaterial3: true,
      brightness: brightness,
    ).textTheme;

    final ColorScheme scheme = brightness == Brightness.light
        ? ColorScheme.light(
            primary: p.primary,
            secondary: AppColors.amber,
            surface: p.surface,
            onSurface: p.text,
            error: AppColors.red,
          )
        : ColorScheme.dark(
            primary: p.primary,
            secondary: AppColors.amber,
            surface: p.surface,
            onSurface: p.text,
            error: AppColors.red,
          );

    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: p.border),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: p.background,
      colorScheme: scheme,
      textTheme: baseText.apply(bodyColor: p.text, displayColor: p.text),
      extensions: [p],
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        hintStyle: TextStyle(color: p.muted, fontSize: 15),
        errorStyle: const TextStyle(color: AppColors.red, fontSize: 12.5),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: p.primary, width: 1.5),
        ),
        errorBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.red),
        ),
        focusedErrorBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.red, width: 1.5),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        type: BottomNavigationBarType.fixed,
        backgroundColor: p.surface,
        selectedItemColor: p.primary,
        unselectedItemColor: p.muted,
        selectedLabelStyle: const TextStyle(fontSize: 11),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        showUnselectedLabels: true,
        elevation: 8,
      ),
    );
  }
}
