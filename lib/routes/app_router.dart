// File overview: Routes/App Router. This file contains the UI or logic for this part of EskwelaVerse.

import 'package:material_ui/material_ui.dart';

import '../screens/create_account_screen.dart';
import '../screens/edit_profile_screen.dart';
import '../screens/appearance_screen.dart';
import '../screens/loading_screen.dart';
import '../models/school.dart';
import '../screens/main_shell.dart';
import '../screens/my_reviews_screen.dart';
import '../screens/saved_schools_screen.dart';
import '../screens/school_details_screen.dart';
import '../screens/sign_in_screen.dart';
import '../screens/forgot_password_screen.dart';
import '../screens/welcome_screen.dart';
import 'app_routes.dart';

/// Builds every route with the same soft fade transition.
class AppRouter {
  AppRouter._();

  // Maps route names and arguments to the appropriate screen and transition.
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final Widget page;

    switch (settings.name) {
      case AppRoutes.signIn:
        page = const SignInScreen();
        break;
      case AppRoutes.forgotPassword:
        page = const ForgotPasswordScreen();
        break;
      case AppRoutes.createAccount:
        page = const CreateAccountScreen();
        break;
      case AppRoutes.loading:
        final Object? args = settings.arguments;
        page = LoadingScreen(
          args: args is LoadingArgs
              ? args
              : const LoadingArgs(
                  message: 'Loading...',
                  nextRoute: AppRoutes.home,
                ),
        );
        break;
      case AppRoutes.home:
        page = const MainShell();
        break;
      case AppRoutes.schoolDetails:
        final Object? school = settings.arguments;
        page = school is School
            ? SchoolDetailsScreen(school: school)
            : const MainShell();
        break;
      case AppRoutes.savedSchools:
        page = const SavedSchoolsScreen();
        break;
      case AppRoutes.myReviews:
        page = const MyReviewsScreen();
        break;
      case AppRoutes.editProfile:
        page = const EditProfileScreen();
        break;
      case AppRoutes.appearance:
        page = const AppearanceScreen();
        break;
      case AppRoutes.welcome:
      default:
        page = const WelcomeScreen();
    }

    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        );
      },
    );
  }
}
