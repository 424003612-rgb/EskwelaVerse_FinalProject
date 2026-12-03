// File overview: Screens/My Reviews Screen. This file contains the UI or logic for this part of EskwelaVerse.

import 'package:material_ui/material_ui.dart';

import '../data/schools_data.dart';
import '../models/review.dart';
import '../models/school.dart';
import '../routes/app_routes.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/school_widgets.dart';

/// Account > My Reviews: every review the signed-in user wrote.
/// A bottom-nav tab tapped here closes the screen and returns its index.
class MyReviewsScreen extends StatelessWidget {
  const MyReviewsScreen({super.key});

  // Opens school details and applies a returned bottom-navigation index when one is selected.
  Future<void> _openSchool(BuildContext context, School school) async {
    final Object? result = await Navigator.pushNamed(
      context,
      AppRoutes.schoolDetails,
      arguments: school,
    );
    if (result is int && context.mounted) {
      Navigator.pop(context, result);
    }
  }

  // Clears the list after a confirmation dialog and updates the screen.
  Future<void> _clearAll(BuildContext context) async {
    final bool ok = await showConfirmDialog(
      context,
      title: 'Delete all your reviews?',
      message: 'Your reviews will be removed from every school.',
      confirmLabel: 'Delete All',
    );
    if (ok && context.mounted) {
      AppScope.read(context).clearMyReviews();
    }
  }

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final AppState state = AppScope.of(context);
    final List<Review> reviews = state.myReviews;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back, color: p.primary),
                    tooltip: 'Back',
                  ),
                  Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: p.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'My Reviews',
                      style: TextStyle(
                        color: p.text,
                        fontSize: 19,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (reviews.isNotEmpty)
                    IconButton(
                      onPressed: () => _clearAll(context),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.red,
                      ),
                      tooltip: 'Delete all',
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 12),
              child: Text(
                reviews.length == 1
                    ? '1 review written'
                    : '${reviews.length} reviews written',
                style: TextStyle(color: p.muted, fontSize: 14),
              ),
            ),
            Expanded(
              child: reviews.isEmpty
                  ? _EmptyMyReviews(p: p, isGuest: state.currentUser == null)
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                      itemCount: reviews.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (BuildContext context, int index) {
                        final Review review = reviews[index];
                        final School? school = schoolById(review.schoolId);
                        return Material(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(16),
                          elevation: 2,
                          shadowColor: const Color(0x26000000),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: school == null
                                ? null
                                : () => _openSchool(context, school),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    school?.name ?? 'Unknown school',
                                    style: TextStyle(
                                      color: p.text,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      StarRating(
                                        rating: review.rating,
                                        size: 18,
                                      ),
                                      const Spacer(),
                                      Builder(
                                        builder: (context) {
                                          final AppState live = AppScope.of(
                                            context,
                                          );
                                          final bool liked = live.hasHearted(
                                            review.id,
                                          );
                                          return InkWell(
                                            onTap: () =>
                                                AppScope.read(context)
                                                    .toggleHeart(review.id),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  liked
                                                      ? Icons.favorite
                                                      : Icons.favorite_border,
                                                  color: AppColors.red,
                                                  size: 18,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  '${review.likes}',
                                                  style: TextStyle(
                                                    color: p.muted,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    review.text,
                                    style: TextStyle(
                                      color: p.muted,
                                      fontSize: 15,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    review.longDateLabel,
                                    style: TextStyle(
                                      color: p.muted,
                                      fontSize: 12,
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
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 4, // Account stays highlighted
        onTap: (int index) => Navigator.pop(context, index),
      ),
    );
  }
}

// _EmptyMyReviews groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _EmptyMyReviews extends StatelessWidget {
  const _EmptyMyReviews({required this.p, required this.isGuest});

  final AppPalette p;
  final bool isGuest;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.chat_bubble_outline_rounded, size: 64, color: p.muted),
            const SizedBox(height: 16),
            Text(
              'No reviews yet',
              style: TextStyle(
                color: p.text,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isGuest
                  ? 'Sign in to write reviews.'
                  : 'Open a school and tap "Review" to share your experience.',
              textAlign: TextAlign.center,
              style: TextStyle(color: p.muted, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
