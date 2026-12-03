// File overview: Screens/Account Tab. This file contains the UI or logic for this part of EskwelaVerse.

import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

// AccountTab groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  // Navigates to the requested account-related route and handles returning to the tab.
  Future<void> _open(BuildContext context, String route) async {
    await Navigator.pushNamed(context, route);
  }

  // Displays an information dialog containing the selected policy or support text.
  Future<void> _showInfo(BuildContext context, String title, String message) {
    final AppPalette p = context.palette;
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: p.surface,
        title: Text(title, style: TextStyle(color: p.text)),
        content: Text(message, style: TextStyle(color: p.muted, height: 1.45)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // Confirms logout before clearing the current session and returning to the welcome flow.
  Future<void> _logout(BuildContext context) async {
    final AppPalette p = context.palette;
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: p.surface,
        title: Text('Log out?', style: TextStyle(color: p.text)),
        content: Text(
          'You will be returned to the Welcome screen.',
          style: TextStyle(color: p.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      AppScope.read(context).signOut();
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.welcome,
        (route) => false,
      );
    }
  }

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final AppState state = AppScope.of(context);
    final UserAccount? user = state.currentUser;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Account',
              style: TextStyle(
                color: p.text,
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            if (user == null)
              _GuestCard(
                onSignIn: () => Navigator.pushNamed(context, AppRoutes.signIn),
                onCreate: () =>
                    Navigator.pushNamed(context, AppRoutes.createAccount),
              )
            else
              _ProfileCard(user: user),
            const SizedBox(height: 18),
            if (user != null) ...[
              _MenuCard(
                children: [
                  _MenuRow(
                    icon: Icons.person_outline_rounded,
                    title: 'Edit Profile',
                    subtitle: 'Update your personal information',
                    onTap: () => _open(context, AppRoutes.editProfile),
                    palette: p,
                  ),
                  _MenuRow(
                    icon: Icons.palette_outlined,
                    title: 'Appearance',
                    subtitle: _themeLabel(state.themeMode),
                    onTap: () => _open(context, AppRoutes.appearance),
                    palette: p,
                    divider: false,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _MenuCard(
                children: [
                  _MenuRow(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: 'My Reviews',
                    subtitle: '${state.myReviews.length} reviews written',
                    onTap: () => _open(context, AppRoutes.myReviews),
                    palette: p,
                  ),
                  _MenuRow(
                    icon: Icons.bookmark_border_rounded,
                    title: 'Saved Schools',
                    subtitle: '${state.savedSchoolIds.length} schools saved',
                    onTap: () => _open(context, AppRoutes.savedSchools),
                    palette: p,
                    divider: false,
                  ),
                ],
              ),
            ] else ...[
              _MenuCard(
                children: [
                  _MenuRow(
                    icon: Icons.palette_outlined,
                    title: 'Appearance',
                    subtitle: _themeLabel(state.themeMode),
                    onTap: () => _open(context, AppRoutes.appearance),
                    palette: p,
                    divider: false,
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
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
                    'About EskwelaVerse',
                    style: TextStyle(
                      color: p.text,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your trusted platform for discovering and reviewing schools across the Philippines.',
                    style: TextStyle(
                      color: p.muted,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _InfoLink(
                    label: 'Privacy Policy',
                    onTap: () => _showInfo(
                      context,
                      'Privacy Policy',
                      'EskwelaVerse is a demonstration app. Account details and activity are stored in memory only and are cleared when the app restarts. No data is sent to a server.',
                    ),
                    color: p.primary,
                  ),
                  _InfoLink(
                    label: 'Terms of Service',
                    onTap: () => _showInfo(
                      context,
                      'Terms of Service',
                      'EskwelaVerse is provided as a demonstration school-discovery app. School details and ratings may include sample data.',
                    ),
                    color: p.primary,
                  ),
                  _InfoLink(
                    label: 'Help & Support',
                    onTap: () => _showInfo(
                      context,
                      'Help & Support',
                      'For this demo, use the school search, school details, saved schools, wheel and reviews features. External support is not configured.',
                    ),
                    color: p.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (user != null)
              AppButton(
                label: 'Logout',
                background: AppColors.red,
                onPressed: () => _logout(context),
              ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                'EskwelaVerse Mobile v1.0.0',
                style: TextStyle(color: p.muted, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Converts the selected ThemeMode into a readable label for the settings screen.
  static String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'Use Device Theme';
      case ThemeMode.light:
        return 'Light Theme';
      case ThemeMode.dark:
        return 'Dark Theme';
    }
  }
}

// _ProfileCard groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user});
  final UserAccount user;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: const BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: const Color(0x33FFFFFF),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0x88FFFFFF), width: 1.5),
            ),
            child: Center(
              child: Text(
                _initials(user.fullName),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xE6FFFFFF),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x3322C55E),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0x8874E5A2)),
                  ),
                  child: Text(
                    user.role,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Creates a short initials string for the avatar when no image is available.
  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts
        .take(2)
        .map((part) => part.isEmpty ? '' : part[0])
        .join()
        .toUpperCase();
  }
}

// _GuestCard groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _GuestCard extends StatelessWidget {
  const _GuestCard({required this.onSignIn, required this.onCreate});
  final VoidCallback onSignIn;
  final VoidCallback onCreate;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: [
          Icon(Icons.account_circle_outlined, size: 54, color: p.primary),
          const SizedBox(height: 10),
          Text(
            'Browsing as a Guest',
            style: TextStyle(
              color: p.text,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Sign in or create an account to save schools and write reviews.',
            textAlign: TextAlign.center,
            style: TextStyle(color: p.muted, fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 14),
          AppButton(label: 'Sign In', onPressed: onSignIn, elevation: 0),
          const SizedBox(height: 8),
          TextButton(onPressed: onCreate, child: const Text('Create Account')),
        ],
      ),
    );
  }
}

// _MenuCard groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.children});
  final List<Widget> children;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: p.border),
      ),
      child: Column(children: children),
    );
  }
}

// _MenuRow groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.palette,
    this.divider = true,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final AppPalette palette;
  final bool divider;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 3,
          ),
          leading: Icon(icon, color: palette.primary, size: 23),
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
          trailing: Icon(Icons.chevron_right, color: palette.muted),
        ),
        if (divider)
          Divider(height: 1, indent: 54, endIndent: 14, color: palette.border),
      ],
    );
  }
}

// _InfoLink groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _InfoLink extends StatelessWidget {
  const _InfoLink({
    required this.label,
    required this.onTap,
    required this.color,
  });
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Icon(Icons.open_in_new, size: 14, color: color),
        ],
      ),
    ),
  );
}
