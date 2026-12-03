// File overview: Screens/Edit Profile Screen. This file contains the UI or logic for this part of EskwelaVerse.

import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';

// EditProfileScreen groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  // Creates the mutable State object used to manage this widget’s interactive UI.
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

// _EditProfileScreenState groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;

  @override
  // Initializes screen-only state and controllers when this widget state is first created.
  void initState() {
    super.initState();
    final user = AppScope.read(context).currentUser;
    _firstName = TextEditingController(text: user?.firstName ?? '');
    _lastName = TextEditingController(text: user?.lastName ?? '');
  }

  @override
  // Releases controllers or animation resources when this widget is removed.
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    super.dispose();
  }

  // Validates profile fields and saves the changed name through shared app state.
  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final error = AppScope.read(context)
        .updateProfile(firstName: _firstName.text, lastName: _lastName.text);
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully.')),
    );
    Navigator.pop(context);
  }

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final user = AppScope.of(context).currentUser;
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: p.text),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Edit Profile',
          style: TextStyle(color: p.text, fontSize: 18),
        ),
        actions: [
          TextButton(onPressed: _save, child: const Text('Save')),
          const SizedBox(width: 8),
        ],
      ),
      body: user == null
          ? Center(
              child: Text(
                'Sign in to edit your profile.',
                style: TextStyle(color: p.muted),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionCard(
                      title: 'Profile Picture',
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 32,
                            backgroundColor: p.field,
                            child: Text(
                              '${user.firstName[0]}${user.lastName[0]}'
                                  .toUpperCase(),
                              style: TextStyle(
                                color: p.primary,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Profile picture',
                                  style: TextStyle(
                                    color: p.text,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () => ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Profile photo upload is not available in this version.',
                                          ),
                                        ),
                                      ),
                                  icon: const Icon(
                                    Icons.camera_alt_outlined,
                                    size: 17,
                                  ),
                                  label: const Text('Change Profile Picture'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _SectionCard(
                      title: 'Personal Information',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _field('First Name', _firstName, p),
                          const SizedBox(height: 16),
                          _field('Last Name', _lastName, p),
                          const SizedBox(height: 4),
                          Text(
                            'Email and account role cannot be changed here.',
                            style: TextStyle(color: p.muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  // Creates a reusable labeled input field with consistent styling and controller wiring.
  Widget _field(String label, TextEditingController controller, AppPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: p.text,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          textCapitalization: TextCapitalization.words,
          validator: (value) => value == null || value.trim().isEmpty
              ? '$label is required.'
              : null,
          style: TextStyle(color: p.text),
          decoration: InputDecoration(hintText: label),
        ),
      ],
    );
  }
}

// _SectionCard groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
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
            title,
            style: TextStyle(
              color: p.text,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
