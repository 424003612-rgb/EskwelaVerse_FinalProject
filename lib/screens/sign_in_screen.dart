// File overview: Screens/Sign In Screen. This file contains the UI or logic for this part of EskwelaVerse.

import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'loading_screen.dart';

/// Sign In screen with email + password validation.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  // Creates the mutable State object used to manage this widget’s interactive UI.
  State<SignInScreen> createState() => _SignInScreenState();
}

// _SignInScreenState groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _SignInScreenState extends State<SignInScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _error;

  @override
  // Releases controllers or animation resources when this widget is removed.
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final String email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Email is required.';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email, like name@example.com.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required.';
    }
    return null;
  }

  // Checks the rating and review text before submitting the review to AppState.
  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final String? error = AppScope.read(context)
        .signIn(_emailController.text, _passwordController.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.loading,
      (route) => false,
      arguments: const LoadingArgs(
        message: 'Signing you in...',
        nextRoute: AppRoutes.home,
      ),
    );
  }

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          GradientHeader(
            title: 'Sign In',
            subtitle: 'Welcome back to EskwelaVerse',
            onBack: () => Navigator.pop(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthField(
                      label: 'Email',
                      hint: 'your.email@example.com',
                      icon: Icons.mail_outline,
                      controller: _emailController,
                      validator: _validateEmail,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    AuthField(
                      label: 'Password',
                      hint: 'Enter your password',
                      icon: Icons.lock_outline,
                      controller: _passwordController,
                      validator: _validatePassword,
                      obscure: true,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.forgotPassword,
                        ),
                        child: const Text('Forgot Password?'),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: const TextStyle(
                          color: AppColors.red,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    AppButton(label: 'Sign In', onPressed: _submit),
                    const SizedBox(height: 20),
                    AuthSwitchLink(
                      prompt: "Don't have an account?",
                      action: 'Create one',
                      onTap: () => Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.createAccount,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
