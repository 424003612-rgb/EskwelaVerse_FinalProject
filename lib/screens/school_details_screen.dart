// File overview: Screens/School Details Screen. This file contains the UI or logic for this part of EskwelaVerse.

import 'package:material_ui/material_ui.dart';

import '../models/review.dart';
import '../models/school.dart';
import '../state/app_state.dart';
import '../widgets/sign_in_prompt.dart';
import 'write_review_sheet.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/school_widgets.dart';

/// School Details: opened from every "View" / "View Details" button.
///
/// The bottom navigation stays visible with the Schools tab highlighted.
/// Tapping a tab closes this screen and returns the tab number (int) to
/// MainShell, which then switches to that tab. The Back arrow returns
/// nothing (null), so the shell stays where it was.
class SchoolDetailsScreen extends StatefulWidget {
  const SchoolDetailsScreen({super.key, required this.school});

  final School school;

  @override
  // Creates the mutable State object used to manage this widget’s interactive UI.
  State<SchoolDetailsScreen> createState() => _SchoolDetailsScreenState();
}

// _SchoolDetailsScreenState groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _SchoolDetailsScreenState extends State<SchoolDetailsScreen> {
  int _tab = 0; // 0 = Overview, 1 = Reviews

  void _note(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // Toggles the school’s saved status for the current account and handles guest restrictions.
  void _toggleSave() {
    final AppState state = AppScope.read(context);
    if (state.currentUser == null) {
      showSignInPrompt(context, 'Please sign in to save schools.');
      return;
    }
    final bool nowSaved = state.toggleSaved(widget.school.id);
    _note(nowSaved ? 'Added to Saved Schools.' : 'Removed from Saved Schools.');
  }

  // Opens the review form and switches to the Reviews tab when a review is submitted.
  Future<void> _writeReview() async {
    final AppState state = AppScope.read(context);
    if (state.currentUser == null) {
      showSignInPrompt(context, 'Please sign in to write a review.');
      return;
    }
    final bool submitted = await showWriteReviewDialog(context, widget.school);
    if (submitted && mounted) {
      setState(() => _tab = 1); // show the new review in the Reviews tab
      _note('Thanks! Your review was posted.');
    }
  }

  // Adds or removes this school from the signed-in user’s wheel and handles guest restrictions.
  void _toggleWheel() {
    final AppState state = AppScope.read(context);
    if (state.currentUser == null) {
      showSignInPrompt(context, 'Please sign in to add schools to the wheel.');
      return;
    }
    final bool nowIn = state.toggleWheel(widget.school.id);
    _note(nowIn ? 'Added to the wheel.' : 'Removed from the wheel.');
  }

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final School school = widget.school;
    final AppState state = AppScope.of(context);
    final List<Review> reviews = state.reviewsForSchool(school.id);
    final bool isSaved = state.isSaved(school.id);
    final bool inWheel = state.isInWheel(school.id);

    return Scaffold(
      backgroundColor: p.background,
      body: Column(
        children: [
          // Blue top bar with Back.
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(gradient: AppColors.headerGradient),
            child: SafeArea(
              bottom: false,
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  label: const Text(
                    'Back',
                    style: TextStyle(color: Colors.white, fontSize: 17),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Banner / logo.
                  Container(
                    width: double.infinity,
                    height: 190,
                    color: Colors.white,
                    child: SchoolLogo(school: school),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          school.name,
                          style: TextStyle(
                            color: p.text,
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 18,
                              color: p.muted,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                school.location,
                                style: TextStyle(color: p.muted, fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Review, Save and Add Wheel all work now.
                        Row(
                          children: [
                            Expanded(
                              child: _ActionButton(
                                icon: Icons.star_outline_rounded,
                                label: 'Review',
                                filled: true,
                                onTap: _writeReview,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ActionButton(
                                icon: isSaved
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                label: isSaved ? 'Saved' : 'Save',
                                activeColor: isSaved ? AppColors.amber : null,
                                onTap: _toggleSave,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ActionButton(
                                icon: Icons.album_outlined,
                                label: inWheel ? 'In Wheel' : 'Add Wheel',
                                activeColor: inWheel ? AppColors.orange : null,
                                onTap: _toggleWheel,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Tabs.
                        Row(
                          children: [
                            Expanded(
                              child: _TabButton(
                                label: 'Overview',
                                selected: _tab == 0,
                                onTap: () => setState(() => _tab = 0),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _TabButton(
                                label: 'Reviews (${reviews.length})',
                                selected: _tab == 1,
                                onTap: () => setState(() => _tab = 1),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        if (_tab == 0)
                          ..._overview(p, school)
                        else
                          ..._reviewList(p, reviews),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 1, // Schools stays highlighted
        onTap: (int index) => Navigator.pop(context, index),
      ),
    );
  }

  List<Widget> _overview(AppPalette p, School school) {
    return [
      _InfoCard(
        title: 'About',
        child: Text(
          school.about,
          style: TextStyle(color: p.muted, fontSize: 16, height: 1.45),
        ),
      ),
      const SizedBox(height: 16),
      _InfoCard(
        title: 'Details',
        child: Column(
          children: [
            _DetailRow(
              label: 'Sector',
              value: Text(
                school.sector,
                style: TextStyle(color: p.text, fontSize: 15),
              ),
            ),
            _DetailRow(
              label: 'Rating',
              value: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: AppColors.amber,
                    size: 20,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    school.rating.toStringAsFixed(1),
                    style: TextStyle(color: p.text, fontSize: 15),
                  ),
                ],
              ),
            ),
            _DetailRow(
              label: 'Website',
              isLast: true,
              value: InkWell(
                onTap: () => _note('Website: ${school.website}'),
                child: Text(
                  'Visit Site',
                  style: TextStyle(
                    color: p.primary,
                    fontSize: 15,
                    decoration: TextDecoration.underline,
                    decorationColor: p.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  // Displays reviews for the selected school, including the reaction controls and empty state.
  List<Widget> _reviewList(AppPalette p, List<Review> reviews) {
    if (reviews.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Center(
            child: Text(
              'No reviews yet',
              style: TextStyle(color: p.muted, fontSize: 15),
            ),
          ),
        ),
      ];
    }
    return [
      for (final Review review in reviews)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _ReviewCard(review: review),
        ),
    ];
  }
}

// _ActionButton groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
    this.activeColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  /// When set (Saved = amber, In Wheel = orange) the button is colored
  /// with white content.
  final Color? activeColor;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final bool colored = filled || activeColor != null;
    final Color fg = colored ? Colors.white : p.text;

    return Material(
      color: activeColor ?? (filled ? p.button : p.field),
      borderRadius: BorderRadius.circular(14),
      elevation: 2,
      shadowColor: const Color(0x26000000),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: fg, size: 22),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: fg, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// _TabButton groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? p.surface : p.field,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? p.primary : p.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(color: selected ? p.text : p.muted, fontSize: 15),
        ),
      ),
    );
  }
}

// _InfoCard groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: p.text,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

// _DetailRow groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final Widget value;
  final bool isLast;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: isLast ? null : Border(bottom: BorderSide(color: p.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: p.muted, fontSize: 15)),
          value,
        ],
      ),
    );
  }
}

/// Simple review card (stars, date, likes, text, author chip).
class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final Review review;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StarRating(rating: review.rating, size: 18),
              const SizedBox(width: 8),
              Text(
                review.dateLabel,
                style: TextStyle(color: p.muted, fontSize: 13),
              ),
              const Spacer(),
              Builder(
                builder: (context) {
                  final AppState state = AppScope.of(context);
                  final bool liked = state.hasHearted(review.id);
                  return InkWell(
                    onTap: () => AppScope.read(context).toggleHeart(review.id),
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            liked
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 18,
                            color: AppColors.red,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${review.likes}',
                            style: TextStyle(color: p.muted, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            review.text,
            style: TextStyle(color: p.text, fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 10),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(
                'by ${review.authorName}',
                style: TextStyle(color: p.muted, fontSize: 13),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.teal.withAlpha(38),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  review.role,
                  style: const TextStyle(
                    color: AppColors.teal,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
