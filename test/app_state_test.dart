
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eskwelaverse/state/app_state.dart';

void main() {
  late AppState appState;

  setUp(() {
    appState = AppState();
  });

  group('AppState Tests', () {
    test('Default theme should be light', () {
      expect(appState.themeMode, ThemeMode.light);
    });

    test('Demo account should sign in successfully', () {
      final result = appState.signIn(
        'juan@example.com',
        'password123',
      );

      expect(result, isNull);
      expect(appState.currentUser?.firstName, 'Juan');
      expect(appState.isGuest, false);
    });

    test('Incorrect password should return an error', () {
      final result = appState.signIn(
        'juan@example.com',
        'wrongpassword',
      );

      expect(result, isNotNull);
      expect(appState.currentUser, isNull);
    });

    test('Guest mode should activate successfully', () {
      appState.continueAsGuest();

      expect(appState.isGuest, true);
      expect(appState.currentUser, isNull);
    });

    test('Registration should create a new account', () {
      final result = appState.register(
        firstName: 'Maria',
        lastName: 'Santos',
        email: 'maria@example.com',
        password: '123456',
        role: 'Student',
      );

      expect(result, isNull);
      expect(appState.currentUser?.fullName, 'Maria Santos');
    });

    test('Duplicate email registration should fail', () {
      appState.register(
        firstName: 'Maria',
        lastName: 'Santos',
        email: 'maria@example.com',
        password: '123456',
        role: 'Student',
      );

      final result = appState.register(
        firstName: 'Anna',
        lastName: 'Reyes',
        email: 'MARIA@example.com',
        password: 'abcdef',
        role: 'Student',
      );

      expect(result, isNotNull);
    });

    test('Signed-in user can save and unsave a school', () {
      appState.signIn('juan@example.com', 'password123');

      expect(appState.toggleSaved('school-1'), true);
      expect(appState.isSaved('school-1'), true);

      expect(appState.toggleSaved('school-1'), false);
      expect(appState.isSaved('school-1'), false);
    });

    test('Guest cannot save a school', () {
      appState.continueAsGuest();

      expect(appState.toggleSaved('school-1'), false);
      expect(appState.isSaved('school-1'), false);
    });

    test('Signed-in user can add a review', () {
      appState.signIn('juan@example.com', 'password123');

      appState.addReview(
        schoolId: 'school-1',
        rating: 5,
        text: 'Excellent school!',
      );

      expect(appState.myReviews.length, 1);
      expect(appState.myReviews.first.rating, 5);
      expect(appState.myReviews.first.text, 'Excellent school!');
    });

    test('Profile can be updated', () {
      appState.signIn('juan@example.com', 'password123');

      final result = appState.updateProfile(
        firstName: 'Pedro',
        lastName: 'Santos',
      );

      expect(result, isNull);
      expect(appState.currentUser?.fullName, 'Pedro Santos');
    });

    test('Theme can be changed to dark mode', () {
      appState.setThemeMode(ThemeMode.dark);

      expect(appState.themeMode, ThemeMode.dark);
    });
  });
}
