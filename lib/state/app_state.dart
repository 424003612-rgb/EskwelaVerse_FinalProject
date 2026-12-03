// File overview: State/App State. This file contains the UI or logic for this part of EskwelaVerse.

import 'package:material_ui/material_ui.dart';

import '../data/reviews_data.dart';
import '../models/review.dart';

/// A registered account (kept in memory only, no backend).
class UserAccount {
  const UserAccount({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.role,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String role;

  String get fullName => '$firstName $lastName';
}

/// App-wide state: theme, accounts, and who is signed in.
class AppState extends ChangeNotifier {
  AppState() {
    // Demo account so you can test Sign In right away.
    _accounts.add(
      const UserAccount(
        firstName: 'Juan',
        lastName: 'Dela Cruz',
        email: 'juan@example.com',
        password: 'password123',
        role: 'Student',
      ),
    );
  }

  // Keeps demo accounts in memory; restarting the app resets this list.
  final List<UserAccount> _accounts = [];

  // Tracks the selected theme so the app can switch between light and dark mode.
  ThemeMode _themeMode = ThemeMode.light;
  // Holds the currently signed-in account; null means no registered user is signed in.
  UserAccount? _currentUser;
  // Separately tracks guest sessions because guests do not have an account record.
  bool _isGuest = false;

  // Saved schools and Wheel schools, kept per signed-in user (by email).
  // Guests have none. Lists keep the order in which schools were added.
  // Maps each account email to its saved school IDs to keep lists separate per user.
  final Map<String, List<String>> _savedByUser = {};
  // Stores each signed-in user's wheel choices as school IDs.
  final Map<String, List<String>> _wheelByUser = {};

  // All reviews (starts with the seed reviews; new ones are added on top).
  // Starts with sample reviews and holds reviews added during this app session.
  final List<Review> _reviews = List<Review>.of(seedReviews);
  int _reviewCounter = 0;
  final String _guestHeartIdentity = 'guest-session';

  ThemeMode get themeMode => _themeMode;
  UserAccount? get currentUser => _currentUser;
  bool get isGuest => _isGuest;

  // Changes the theme and notifies listening screens to redraw with the new appearance.
  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  /// Updates the signed-in user's name while retaining account credentials.
  /// Returns an error message, or null when the profile was updated.
  // Validates and updates the signed-in user's name without changing their credentials.
  String? updateProfile({required String firstName, required String lastName}) {
    final UserAccount? user = _currentUser;
    if (user == null) return 'Please sign in to edit your profile.';

    final String cleanFirst = firstName.trim();
    final String cleanLast = lastName.trim();
    if (cleanFirst.isEmpty || cleanLast.isEmpty) {
      return 'First name and last name are required.';
    }

    final UserAccount updated = UserAccount(
      firstName: cleanFirst,
      lastName: cleanLast,
      email: user.email,
      password: user.password,
      role: user.role,
    );
    final int index = _accounts.indexWhere((a) => a.email == user.email);
    if (index >= 0) _accounts[index] = updated;
    _currentUser = updated;
    notifyListeners();
    return null;
  }

  /// Returns an error message, or null when the account was created.
  // Creates an in-memory account after checking that the email is not already used.
  String? register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String role,
  }) {
    final String cleanEmail = email.trim().toLowerCase();
    if (_accounts.any((a) => a.email == cleanEmail)) {
      return 'An account with this email already exists.';
    }

    final UserAccount account = UserAccount(
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      email: cleanEmail,
      password: password,
      role: role,
    );
    _accounts.add(account);
    _currentUser = account;
    _isGuest = false;
    notifyListeners();
    return null;
  }

  /// Returns an error message, or null when sign-in succeeded.
  // Checks the supplied credentials against the demo accounts stored in memory.
  String? signIn(String email, String password) {
    final String cleanEmail = email.trim().toLowerCase();

    UserAccount? match;
    for (final UserAccount account in _accounts) {
      if (account.email == cleanEmail) {
        match = account;
      }
    }

    if (match == null) {
      return 'No account found for this email. Create one first.';
    }
    if (match.password != password) {
      return 'Incorrect password. Please try again.';
    }

    _currentUser = match;
    _isGuest = false;
    notifyListeners();
    return null;
  }

  // Starts a guest session without creating or selecting a registered account.
  void continueAsGuest() {
    _currentUser = null;
    _isGuest = true;
    notifyListeners();
  }

  // Clears the current session so the app returns to its signed-out state.
  void signOut() {
    _currentUser = null;
    _isGuest = false;
    notifyListeners();
  }

  // ---------------------------------------------------------------
  // Saved schools + Wheel schools (Phase 3)
  // ---------------------------------------------------------------

  List<String> get savedSchoolIds => _idsOf(_savedByUser);
  List<String> get wheelSchoolIds => _idsOf(_wheelByUser);

  bool isSaved(String schoolId) => savedSchoolIds.contains(schoolId);
  bool isInWheel(String schoolId) => wheelSchoolIds.contains(schoolId);

  /// Saves the school, or un-saves it when it was already saved.
  /// Returns true when the school is saved after the call.
  // Reuses the shared toggle helper to add or remove a saved school.
  bool toggleSaved(String schoolId) => _toggle(_savedByUser, schoolId);

  /// Adds the school to the wheel, or removes it when it was in the wheel.
  /// Returns true when the school is in the wheel after the call.
  // Reuses the toggle helper to add or remove a school from the wheel.
  bool toggleWheel(String schoolId) => _toggle(_wheelByUser, schoolId);

  void removeFromWheel(String schoolId) {
    final UserAccount? user = _currentUser;
    if (user == null) {
      return;
    }
    _wheelByUser[user.email]?.remove(schoolId);
    notifyListeners();
  }

  void clearSaved() {
    final UserAccount? user = _currentUser;
    if (user == null) {
      return;
    }
    _savedByUser[user.email]?.clear();
    notifyListeners();
  }

  void clearWheel() {
    final UserAccount? user = _currentUser;
    if (user == null) {
      return;
    }
    _wheelByUser[user.email]?.clear();
    notifyListeners();
  }

  // ---------------------------------------------------------------
  // Reviews (Phase 4)
  // ---------------------------------------------------------------

  /// Reviews of one school, newest first.
  List<Review> reviewsForSchool(String schoolId) {
    return _reviews.where((Review r) => r.schoolId == schoolId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Reviews written by the signed-in user, newest first.
  List<Review> get myReviews {
    final UserAccount? user = _currentUser;
    if (user == null) {
      return const <Review>[];
    }
    return _reviews.where((Review r) => r.authorEmail == user.email).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// The 4 most-liked reviews (shown on Home).
  List<Review> get trendingReviews {
    final List<Review> sorted = List<Review>.of(_reviews)
      ..sort((a, b) => b.likes.compareTo(a.likes));
    return sorted.take(4).toList();
  }

  /// Adds a review for the signed-in user (guests are ignored).
  // Adds a new review for the signed-in account; guests are not assigned an author email.
  void addReview({
    required String schoolId,
    required int rating,
    required String text,
  }) {
    final UserAccount? user = _currentUser;
    if (user == null) {
      return;
    }
    _reviewCounter++;
    _reviews.add(
      Review(
        id: 'r-user-$_reviewCounter',
        schoolId: schoolId,
        authorName: user.fullName,
        rating: rating,
        text: text.trim(),
        date: DateTime.now(),
        role: user.role,
        authorEmail: user.email,
      ),
    );
    notifyListeners();
  }

  /// Current identity key; guests can also react to reviews.
  String get heartIdentity =>
      _currentUser?.email ?? (_isGuest ? _guestHeartIdentity : '');

  // Checks whether the current identity has already reacted to this review.
  bool hasHearted(String reviewId) {
    Review? review;
    for (final Review r in _reviews) {
      if (r.id == reviewId) {
        review = r;
        break;
      }
    }
    return review != null &&
        review.likedBy.contains(heartIdentity) &&
        heartIdentity.isNotEmpty;
  }

  // Adds or removes the current identity from a review’s liked-by set and adjusts its count.
  void toggleHeart(String reviewId) {
    final String identity = heartIdentity;
    if (identity.isEmpty) return;
    final int index = _reviews.indexWhere((r) => r.id == reviewId);
    if (index < 0) return;
    final Review old = _reviews[index];
    final Set<String> users = Set<String>.of(old.likedBy);
    final bool remove = users.remove(identity);
    if (!remove) users.add(identity);
    _reviews[index] = old.copyWith(
      likes: old.likes + (remove ? -1 : 1),
      likedBy: users,
    );
    notifyListeners();
  }

  /// Changes a password using the mock reset flow's email check.
  String? resetPassword(String email, String newPassword) {
    final String clean = email.trim().toLowerCase();
    final int index = _accounts.indexWhere((a) => a.email == clean);
    if (index < 0) return 'No account found for this email.';
    final UserAccount old = _accounts[index];
    final UserAccount updated = UserAccount(
      firstName: old.firstName,
      lastName: old.lastName,
      email: old.email,
      password: newPassword,
      role: old.role,
    );
    _accounts[index] = updated;
    if (_currentUser?.email == clean) _currentUser = updated;
    notifyListeners();
    return null;
  }

  /// Removes every review written by the signed-in user.
  void clearMyReviews() {
    final UserAccount? user = _currentUser;
    if (user == null) {
      return;
    }
    _reviews.removeWhere((Review r) => r.authorEmail == user.email);
    notifyListeners();
  }

  // Returns an immutable list of IDs belonging to the current signed-in account.
  List<String> _idsOf(Map<String, List<String>> store) {
    final UserAccount? user = _currentUser;
    if (user == null) {
      return const <String>[];
    }
    return List<String>.unmodifiable(store[user.email] ?? const <String>[]);
  }

  // Adds or removes an ID in a per-account list, then notifies listeners of the change.
  bool _toggle(Map<String, List<String>> store, String schoolId) {
    final UserAccount? user = _currentUser;
    if (user == null) {
      return false; // guests cannot save
    }
    final List<String> ids = store.putIfAbsent(user.email, () => <String>[]);
    final bool nowIn;
    if (ids.contains(schoolId)) {
      ids.remove(schoolId);
      nowIn = false;
    } else {
      ids.add(schoolId);
      nowIn = true;
    }
    notifyListeners();
    return nowIn;
  }
}

/// Gives every widget access to [AppState] without extra packages.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  /// Use inside build(): the widget rebuilds when the state changes.
  static AppState of(BuildContext context) {
    final AppScope? scope = context
        .dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found above this widget.');
    return scope!.notifier!;
  }

  /// Use inside button handlers: reads the state without subscribing.
  static AppState read(BuildContext context) {
    final AppScope? scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found above this widget.');
    return scope!.notifier!;
  }
}
