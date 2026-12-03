// File overview: Screens/Home Tab. This file contains the UI or logic for this part of EskwelaVerse.

import 'package:material_ui/material_ui.dart';

import '../data/schools_data.dart';
import '../models/review.dart';
import '../models/school.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/school_widgets.dart';

/// Home tab: gradient header, search card, Featured Schools carousel and
/// Trending Reviews.
class HomeTab extends StatefulWidget {
  const HomeTab({
    super.key,
    required this.onSearch,
    required this.onOpenSchool,
    required this.onOpenAccount,
  });

  /// Called with the typed text when the user submits the search field.
  final ValueChanged<String> onSearch;

  /// Called when a school should be opened (View Details / review tile).
  final ValueChanged<School> onOpenSchool;

  /// Opens the existing Account tab from the home profile button.
  final VoidCallback onOpenAccount;

  @override
  // Creates the mutable State object used to manage this widget’s interactive UI.
  State<HomeTab> createState() => _HomeTabState();
}

// _HomeTabState groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _HomeTabState extends State<HomeTab> {
  final TextEditingController _search = TextEditingController();

  @override
  // Releases controllers or animation resources when this widget is removed.
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  // Passes the search text to the Schools tab so the list can be filtered there.
  void _submitSearch(String value) {
    widget.onSearch(value.trim());
    _search.clear();
  }

  // Calls the screen’s supplied handler to open details for the selected school.
  void _openDetails(School school) => widget.onOpenSchool(school);

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final UserAccount? user = AppScope.of(context).currentUser;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header + floating search card.
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: AppColors.headerGradient,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 64),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Image.asset(
                                    'assets/images/eskwelaverse_logo.png',
                                    width: 34,
                                    height: 34,
                                    fit: BoxFit.contain,
                                  ),
                                  SizedBox(width: 9),
                                  Expanded(
                                    child: Text(
                                      'EskwelaVerse',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Find your perfect school',
                                style: TextStyle(
                                  color: Color(0xE6FFFFFF),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _ProfileAvatar(user: user, onTap: widget.onOpenAccount),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 20,
                right: 20,
                bottom: -32,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1F000000),
                        blurRadius: 16,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    onSubmitted: _submitSearch,
                    style: TextStyle(color: p.text, fontSize: 15),
                    decoration: InputDecoration(
                      hintText: 'Search schools...',
                      prefixIcon: Icon(Icons.search, color: p.muted),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 56),

          // Featured Schools title.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Icon(
                  Icons.star_border_rounded,
                  color: AppColors.amber,
                  size: 26,
                ),
                const SizedBox(width: 8),
                Text(
                  'Featured Schools',
                  style: TextStyle(
                    color: p.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          _FeaturedCarousel(schools: featuredSchools, onView: _openDetails),
          const SizedBox(height: 24),

          // Trending Reviews title.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Icon(
                  Icons.trending_up_rounded,
                  color: AppColors.teal,
                  size: 26,
                ),
                const SizedBox(width: 8),
                Text(
                  'Trending Reviews',
                  style: TextStyle(
                    color: p.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Review tiles (skip a review if its school cannot be found).
          for (final Review review in AppScope.of(context).trendingReviews)
            if (schoolById(review.schoolId) != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: ReviewTile(
                  review: review,
                  schoolName: schoolById(review.schoolId)!.name,
                  onTap: () => _openDetails(schoolById(review.schoolId)!),
                ),
              ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

/// Round avatar at the top right of the header.
class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.user, required this.onTap});

  final UserAccount? user;
  final VoidCallback onTap;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final String first = user?.firstName ?? '';

    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: first.isNotEmpty
              ? Text(
                  first.substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                )
              : const Icon(
                  Icons.person_outline,
                  color: AppColors.navy,
                  size: 23,
                ),
        ),
      ),
    );
  }
}

/// One card at a time with a peek of the neighbours, Prev/Next buttons
/// over the card edges, and page dots underneath.
class _FeaturedCarousel extends StatefulWidget {
  const _FeaturedCarousel({required this.schools, required this.onView});

  final List<School> schools;
  final ValueChanged<School> onView;

  @override
  // Creates the mutable State object used to manage this widget’s interactive UI.
  State<_FeaturedCarousel> createState() => _FeaturedCarouselState();
}

// _FeaturedCarouselState groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _FeaturedCarouselState extends State<_FeaturedCarousel> {
  static const Duration _slide = Duration(milliseconds: 320);

  final PageController _controller = PageController(viewportFraction: 0.91);
  int _page = 0;

  @override
  // Releases controllers or animation resources when this widget is removed.
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Moves the featured carousel to the requested page and keeps the page indicator in sync.
  void _goTo(int page) {
    _controller.animateToPage(page, duration: _slide, curve: Curves.easeOut);
  }

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final int count = widget.schools.length;

    return Column(
      children: [
        SizedBox(
          height: 414,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PageView.builder(
                controller: _controller,
                itemCount: count,
                onPageChanged: (value) => setState(() => _page = value),
                itemBuilder: (context, index) {
                  final School school = widget.schools[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 6,
                    ),
                    child: FeaturedCard(
                      school: school,
                      onView: () => widget.onView(school),
                    ),
                  );
                },
              ),
              if (_page > 0)
                Positioned(
                  left: 6,
                  top: 112,
                  child: _RoundArrow(
                    icon: Icons.chevron_left,
                    onTap: () => _goTo(_page - 1),
                  ),
                ),
              if (_page < count - 1)
                Positioned(
                  right: 6,
                  top: 112,
                  child: _RoundArrow(
                    icon: Icons.chevron_right,
                    onTap: () => _goTo(_page + 1),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(count, (index) {
            final bool active = index == _page;
            return GestureDetector(
              onTap: () => _goTo(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: active ? 32 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: active ? p.primary : p.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

// _RoundArrow groups related UI, data, or behavior so this part of the app can be reused or managed clearly.
class _RoundArrow extends StatelessWidget {
  const _RoundArrow({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  // Builds this widget’s UI; Flutter calls it again when relevant state or inputs change.
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;

    return Material(
      color: p.surface,
      shape: const CircleBorder(),
      elevation: 4,
      shadowColor: const Color(0x40000000),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: p.primary, size: 28),
        ),
      ),
    );
  }
}
