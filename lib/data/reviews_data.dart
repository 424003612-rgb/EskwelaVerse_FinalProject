// File overview: Data/Reviews Data. This file contains the UI or logic for this part of EskwelaVerse.

import '../models/review.dart';

/// Seed reviews (in memory). Phase 4 will let users add more.
final List<Review> seedReviews = [
  Review(
    id: 'r-ateneo-1',
    schoolId: 'ateneo',
    authorName: 'Miguel Santos',
    rating: 5,
    text: 'Cura personalis - holistic education at its finest!',
    date: DateTime(2026, 11, 20),
    likes: 31,
  ),
  Review(
    id: 'r-up-1',
    schoolId: 'up-diliman',
    authorName: 'Maria Santos',
    rating: 5,
    text: 'Best university in the Philippines! Excellent facilities and professors.',
    date: DateTime(2026, 11, 12),
    likes: 24,
  ),
  Review(
    id: 'r-up-2',
    schoolId: 'up-diliman',
    authorName: 'Carlos Reyes',
    rating: 5,
    text: 'The academic freedom and quality of education here is unmatched.',
    date: DateTime(2026, 11, 8),
    likes: 18,
  ),
  Review(
    id: 'r-up-3',
    schoolId: 'up-diliman',
    authorName: 'Ana Cruz',
    rating: 4,
    text: 'Great campus environment, but can be very competitive.',
    date: DateTime(2026, 10, 30),
    likes: 12,
  ),
  Review(
    id: 'r-up-4',
    schoolId: 'up-diliman',
    authorName: 'Paolo Mendoza',
    rating: 4,
    text: 'Affordable tuition and amazing organizations to join.',
    date: DateTime(2026, 10, 18),
    likes: 9,
  ),
  Review(
    id: 'r-dlsu-1',
    schoolId: 'dlsu',
    authorName: 'Sofia Lim',
    rating: 5,
    text: 'Strong business and engineering programs with great industry links.',
    date: DateTime(2026, 11, 15),
    likes: 15,
  ),
  Review(
    id: 'r-pup-1',
    schoolId: 'pup-main',
    authorName: 'Rico Villanueva',
    rating: 4,
    text: 'Practical learning and a very supportive community.',
    date: DateTime(2026, 11, 3),
    likes: 7,
  ),
];

/// Reviews shown in "Trending Reviews" on Home: the 4 most-liked reviews
/// (Miguel's has the most likes, so it comes first, as in the design).
List<Review> get trendingReviews {
  final List<Review> sorted = List<Review>.of(seedReviews)
    ..sort((a, b) => b.likes.compareTo(a.likes));
  return sorted.take(4).toList();
}
