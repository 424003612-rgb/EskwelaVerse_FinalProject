/// One school shown in the app.
/// (A Review model is added in the Reviews phase.)
class School {
  const School({
    required this.id,
    required this.name,
    required this.city,
    required this.category,
    required this.sector,
    required this.rating,
    required this.about,
    required this.website,
    this.region = 'NCR',
    this.logoAsset,
    this.distanceKm,
  });

  final String id;
  final String name;
  final String city;
  final String region; // e.g. "NCR"
  final String category; // University, College, Technical ...
  final String sector; // "Public" or "Private"
  final double rating;
  final String about;
  final String website;
  final String? logoAsset; // e.g. assets/images/up_diliman.png (optional)
  final double? distanceKm; // used by Near Me later

  /// "Quezon City, NCR"
  String get location => '$city, $region';

  /// Up to 3 capital letters, used by the logo placeholder (e.g. "UPD").
  String get initials {
    final StringBuffer buffer = StringBuffer();
    for (final String word in name.split(' ')) {
      if (word.isEmpty) {
        continue;
      }
      final int code = word.codeUnitAt(0);
      final bool isCapital = code >= 65 && code <= 90; // A-Z
      if (isCapital && buffer.length < 3) {
        buffer.write(word[0]);
      }
    }
    return buffer.toString();
  }
}
