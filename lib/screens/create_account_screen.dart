// File overview: Screens/Create Account Screen. This file contains the UI or logic for this part of EskwelaVerse.

import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'loading_screen.dart';

/// Create Account screen: names, email, password and role.
class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  // Creates the mutable State object used to manage this widget’s interactive UI.
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

// _CreateAccountScreenState groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _CreateAccountScreenState extends State<CreateAccountScreen> {
  static const List<String> _roles = ['Student', 'Parent', 'Teacher'];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String _role = _roles.first;
  String? _error;

  @override
  // Releases controllers or animation resources when this widget is removed.
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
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
    if (value.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    return null;
  }

  // Checks the rating and review text before submitting the review to AppState.
  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final String? error = AppScope.read(context).register(
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      role: _role,
    );
    if (error != null) {
      setState(() => _error = error);
      return;
    }

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.loading,
      (route) => false,
      arguments: const LoadingArgs(
        message: 'Creating your account...',
        nextRoute: AppRoutes.home,
      ),
    );
  }

  // Builds the role selector and updates the selected role when the user chooses one.
  Widget _roleDropdown(AppPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'I am a...',
          style: TextStyle(
            color: p.text,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.border),
          ),
          child: Row(
            children: [
              Icon(Icons.groups_outlined, color: p.muted),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _role,
                    isExpanded: true,
                    dropdownColor: p.surface,
                    style: TextStyle(color: p.text, fontSize: 16),
                    icon: Icon(Icons.keyboard_arrow_down, color: p.muted),
                    items: _roles
                        .map(
                          (role) => DropdownMenuItem<String>(
                            value: role,
                            child: Text(role),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _role = value);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;

    return Scaffold(
      body: Column(
        children: [
          GradientHeader(
            title: 'Create Account',
            subtitle: 'Join EskwelaVerse today',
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
                      label: 'First Name',
                      hint: 'Juan',
                      icon: Icons.person_outline,
                      controller: _firstNameController,
                      validator: (v) => _validateRequired(v, 'First name'),
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    AuthField(
                      label: 'Last Name',
                      hint: 'Dela Cruz',
                      icon: Icons.person_outline,
                      controller: _lastNameController,
                      validator: (v) => _validateRequired(v, 'Last name'),
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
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
                      hint: 'Create a password',
                      icon: Icons.lock_outline,
                      controller: _passwordController,
                      validator: _validatePassword,
                      obscure: true,
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: 16),
                    _roleDropdown(p),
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
                    AppButton(
                      label: 'Create Account',
                      onPressed: _submit,
                      background: AppColors.navy,
                    ),
                    const SizedBox(height: 20),
                    AuthSwitchLink(
                      prompt: 'Already have an account?',
                      action: 'Sign in',
                      onTap: () => Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.signIn,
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
