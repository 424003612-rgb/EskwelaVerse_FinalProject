// File overview: Screens/Welcome Screen. This file contains the UI or logic for this part of EskwelaVerse.

import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'loading_screen.dart';

/// Welcome screen: Sign In, Create Account, or Continue as Guest.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  // Starts the guest flow and advances to the main app without creating an account.
  void _continueAsGuest(BuildContext context) {
    AppScope.read(context).continueAsGuest();
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.loading,
      (route) => false,
      arguments: const LoadingArgs(
        message: 'Entering as guest...',
        nextRoute: AppRoutes.home,
      ),
    );
  }

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        child: Column(
          children: [
            // Top area: logo + welcome text (scrolls on very small screens).
            Expanded(
              child: SafeArea(
                bottom: false,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              LogoMark(onGradient: true),
                              SizedBox(height: 32),
                              Text(
                                'Welcome to',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'EskwelaVerse',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 34,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 16),
                              Text(
                                'Discover and review schools across the Philippines',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xE6FFFFFF),
                                  fontSize: 17,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            // Bottom sheet with the three entry buttons.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppButton(
                        label: 'Sign In',
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.signIn),
                      ),
                      const SizedBox(height: 12),
                      AppButton(
                        label: 'Create Account',
                        background: AppColors.navy,
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.createAccount,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: Divider(color: p.border)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'or',
                              style: TextStyle(color: p.muted, fontSize: 14),
                            ),
                          ),
                          Expanded(child: Divider(color: p.border)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      AppButton(
                        label: 'Continue as Guest',
                        background: p.field,
                        foreground: p.text,
                        elevation: 0,
                        onPressed: () => _continueAsGuest(context),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'By continuing, you agree to our Terms of Service and Privacy Policy',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: p.muted, fontSize: 12),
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
