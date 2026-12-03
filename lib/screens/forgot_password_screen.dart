// File overview: Screens/Forgot Password Screen. This file contains the UI or logic for this part of EskwelaVerse.

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

// ForgotPasswordScreen groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  // Creates the mutable State object used to manage this widget’s interactive UI.
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

// _ForgotPasswordScreenState groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  final _otp = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;
  bool _sent = false, _verified = false, _busy = false;
  String _mockOtp = '';
  @override
  // Releases controllers or animation resources when this widget is removed.
  void dispose() {
    _email.dispose();
    _otp.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  // Validates the email, then simulates sending an OTP and auto-fills a demo code after two seconds.
  void _send() {
    final e = _email.text.trim();
    if (!e.contains('@') || !e.contains('.')) {
      setState(() => _error = 'Enter a valid email address.');
      return;
    }
    setState(() {
      _error = null;
      _sent = true;
      _verified = false;
      _busy = true;
      _otp.clear();
    });
    Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _mockOtp = '482916';
        _otp.text = _mockOtp;
        _busy = false;
      });
    });
  }

  // Compares the entered code with the mock OTP before unlocking password fields.
  void _verify() {
    if (_otp.text.trim() == _mockOtp && _mockOtp.isNotEmpty) {
      setState(() {
        _verified = true;
        _error = null;
      });
    } else {
      setState(() => _error = 'OTP does not match.');
    }
  }

  // Validates both new-password fields and asks AppState to update the demo account password.
  void _update() {
    if (_password.text.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters.');
      return;
    }
    if (_password.text != _confirm.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }
    final msg = AppScope.read(context)
        .resetPassword(_email.text, _password.text);
    setState(
      () => _error =
          msg ??
          'Password updated! You can now sign in with your new password.',
    );
    if (msg == null) {
      setState(() => _verified = false);
    }
  }

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      body: Column(
        children: [
          GradientHeader(
            title: 'Forgot Password',
            subtitle: 'Reset your password',
            onBack: () => Navigator.pop(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Step 1 – Email Address',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppButton(label: 'Send', onPressed: _send),
                  const Divider(height: 32),
                  const Text(
                    'Step 2 – OTP Verification',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _otp,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'OTP Verification',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (_busy)
                    const Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('Sending mock OTP...'),
                    ),
                  if (_mockOtp.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        'Mock OTP: $_mockOtp (auto-filled after 2 seconds)',
                        style: TextStyle(color: AppColors.teal),
                      ),
                    ),
                  const SizedBox(height: 12),
                  AppButton(label: 'Verify OTP & Continue', onPressed: _verify),
                  const Divider(height: 32),
                  const Text(
                    'Step 3 – Update Password',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _password,
                    obscureText: true,
                    enabled: _verified,
                    decoration: const InputDecoration(
                      labelText: 'Enter New Password',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _confirm,
                    obscureText: true,
                    enabled: _verified,
                    decoration: const InputDecoration(
                      labelText: 'Confirm New Password',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    label: 'Update Password',
                    onPressed: () {
                      if (_verified) {
                        _update();
                      } else {
                        setState(() => _error = 'Verify the OTP first.');
                      }
                    },
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        _error!,
                        style: TextStyle(
                          color: _error!.startsWith('Password updated')
                              ? AppColors.teal
                              : AppColors.red,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
