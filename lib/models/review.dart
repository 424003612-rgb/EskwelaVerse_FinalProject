/// One review written about a school.
class Review {
  const Review({
    required this.id,
    required this.schoolId,
    required this.authorName,
    required this.rating,
    required this.text,
    required this.date,
    this.role = 'Student',
    this.likes = 0,
    this.authorEmail = '',
    this.likedBy = const <String>{},
  });

  final String id;
  final String schoolId; // matches School.id
  final String authorName;
  final int rating; // 1 to 5 stars
  final String text;
  final DateTime date;
  final String role; // "Student" ...
  final int likes;
  final String authorEmail; // '' for seed reviews, else the writer's email
  final Set<String> likedBy;

  Review copyWith({int? likes, Set<String>? likedBy}) => Review(
    id: id,
    schoolId: schoolId,
    authorName: authorName,
    rating: rating,
    text: text,
    date: date,
    role: role,
    likes: likes ?? this.likes,
    authorEmail: authorEmail,
    likedBy: likedBy ?? this.likedBy,
  );

  /// "November 27, 2026" (used on My Reviews).
  String get longDateLabel {
    const List<String> months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  /// yyyy-MM-dd (used on the School Details Reviews tab).
  String get dateLabel {
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }
}
