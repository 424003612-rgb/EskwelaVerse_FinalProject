// File overview: Data/Schools Data. This file contains the UI or logic for this part of EskwelaVerse.

import '../models/school.dart';

/// Sample schools: exactly 15 (the app shows the real count).
/// The first 5 are the "Featured" schools on the Home carousel.
///
/// Logo files: put them in assets/images/ using the names below.
/// Until a file exists, a colored initials placeholder is shown.
const List<School> sampleSchools = [
  School(
    id: 'up-diliman',
    name: 'University of the Philippines Diliman',
    city: 'Quezon City',
    category: 'University',
    sector: 'Public',
    rating: 4.8,
    about: 'Premier state university offering comprehensive programs in arts, sciences, and engineering',
    website: 'https://www.upd.edu.ph',
    logoAsset: 'assets/images/up_diliman.png',
  ),
  School(
    id: 'ateneo',
    name: 'Ateneo de Manila University',
    city: 'Quezon City',
    category: 'University',
    sector: 'Private',
    rating: 4.8,
    about: 'Jesuit university known for holistic, values-centered education.',
    website: 'https://www.ateneo.edu',
    logoAsset: 'assets/images/ateneo.png',
  ),
  School(
    id: 'pup-main',
    name: 'Polytechnic University of the Philippines – Main',
    city: 'Manila',
    category: 'University',
    sector: 'Public',
    rating: 4.5,
    about: 'State university offering accessible, practical programs in technology, business, and education.',
    website: 'https://www.pup.edu.ph',
    logoAsset: 'assets/images/pup.png',
  ),
  School(
    id: 'dlsu',
    name: 'De La Salle University',
    city: 'Manila',
    category: 'University',
    sector: 'Private',
    rating: 4.7,
    about: 'Lasallian university recognized for business, engineering, and science programs.',
    website: 'https://www.dlsu.edu.ph',
    logoAsset: 'assets/images/dlsu.png',
  ),
  School(
    id: 'tup-manila',
    name: 'Technological University of the Philippines',
    city: 'Manila',
    category: 'Technical',
    sector: 'Public',
    rating: 4.2,
    about: 'State university focused on engineering and technology education.',
    website: 'https://tup.edu.ph',
    logoAsset: 'assets/images/tup.png',
    distanceKm: 2.3,
  ),
  School(
    id: 'ntc',
    name: 'National Teachers College',
    city: 'Manila',
    category: 'College',
    sector: 'Private',
    rating: 4.0,
    about: 'Private college in Manila known for teacher education and education-related programs.',
    website: 'https://www.ntc.edu.ph',
    logoAsset: 'assets/images/ntc.png',
  ),
  School(
    id: 'ust',
    name: 'University of Santo Tomas',
    city: 'Manila',
    category: 'University',
    sector: 'Private',
    rating: 4.6,
    about: 'Catholic university in Manila with a wide range of programs, including health sciences and arts.',
    website: 'https://www.ust.edu.ph',
    logoAsset: 'assets/images/ust.png',
  ),
  School(
    id: 'feu',
    name: 'Far Eastern University',
    city: 'Manila',
    category: 'University',
    sector: 'Private',
    rating: 4.3,
    about: 'Private university in Manila with programs in business, arts, and sciences.',
    website: 'https://www.feu.edu.ph',
    logoAsset: 'assets/images/feu.png',
  ),
  School(
    id: 'mapua',
    name: 'Mapúa University',
    city: 'Manila',
    category: 'University',
    sector: 'Private',
    rating: 4.4,
    about: 'Private university in Intramuros known for engineering, architecture, and technology programs.',
    website: 'https://www.mapua.edu.ph',
    logoAsset: 'assets/images/mapua.png',
  ),
  School(
    id: 'plm',
    name: 'Pamantasan ng Lungsod ng Maynila',
    city: 'Manila',
    category: 'University',
    sector: 'Public',
    rating: 4.1,
    about: 'City-run university in Manila offering affordable programs for local students.',
    website: 'https://www.plm.edu.ph',
    logoAsset: 'assets/images/plm.png',
  ),
  School(
    id: 'qcu',
    name: 'Quezon City University',
    city: 'Quezon City',
    category: 'College',
    sector: 'Public',
    rating: 4.0,
    about: 'City-run university in Quezon City with affordable programs in technology and business.',
    website: 'https://qcu.edu.ph',
    logoAsset: 'assets/images/qcu.png',
  ),
  School(
    id: 'miriam',
    name: 'Miriam College',
    city: 'Quezon City',
    category: 'College',
    sector: 'Private',
    rating: 4.4,
    about: 'Private college in Quezon City with a focus on values, leadership, and social awareness.',
    website: 'https://www.mc.edu.ph',
    logoAsset: 'assets/images/miriam.png',
  ),
  School(
    id: 'tip',
    name: 'Technological Institute of the Philippines',
    city: 'Quezon City',
    category: 'Technical',
    sector: 'Private',
    rating: 4.1,
    about: 'Private institute focused on engineering, architecture, and information technology.',
    website: 'https://www.tip.edu.ph',
    logoAsset: 'assets/images/tip.png',
  ),
  School(
    id: 'rtu',
    name: 'Rizal Technological University',
    city: 'Mandaluyong',
    category: 'Technical',
    sector: 'Public',
    rating: 4.0,
    about: 'State university in Mandaluyong offering technical, engineering, and business programs.',
    website: 'https://www.rtu.edu.ph',
    logoAsset: 'assets/images/rtu.png',
  ),
  School(
    id: 'umak',
    name: 'University of Makati',
    city: 'Makati',
    category: 'University',
    sector: 'Public',
    rating: 4.2,
    about: 'City-run university in Makati with a wide range of affordable programs.',
    website: 'https://www.umak.edu.ph',
    logoAsset: 'assets/images/umak.png',
  ),
];

/// Schools shown in the Home carousel (first 5).
List<School> get featuredSchools => sampleSchools.take(5).toList();

/// Finds a school by its id (null when there is no such school).
School? schoolById(String id) {
  for (final School school in sampleSchools) {
    if (school.id == id) {
      return school;
    }
  }
  return null;
}

/// Category names for the filter (e.g. College, Technical, University).
List<String> get schoolCategories {
  final List<String> list = sampleSchools
      .map((School s) => s.category)
      .toSet()
      .toList();
  list.sort();
  return list;
}

/// City names for the "All Locations" filter.
List<String> get schoolCities {
  final List<String> list = sampleSchools
      .map((School s) => s.city)
      .toSet()
      .toList();
  list.sort();
  return list;
}
