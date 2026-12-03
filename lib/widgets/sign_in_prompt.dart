// File overview: Widgets/Sign In Prompt. This file contains the UI or logic for this part of EskwelaVerse.

import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../theme/app_theme.dart';

/// Asks a guest to sign in before saving, reviewing or using the wheel.
/// "Sign In" goes to the Sign In screen; "Not now" just closes the dialog.
Future<void> showSignInPrompt(BuildContext context, String message) async {
  final bool? goSignIn = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      final AppPalette p = dialogContext.palette;

      return AlertDialog(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Sign in required',
          style: TextStyle(color: p.text, fontSize: 18),
        ),
        content: Text(message, style: TextStyle(color: p.muted, fontSize: 15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Not now', style: TextStyle(color: p.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Sign In', style: TextStyle(color: p.primary)),
          ),
        ],
      );
    },
  );

  if (goSignIn == true && context.mounted) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.signIn,
      (Route<dynamic> route) => false,
    );
  }
}
