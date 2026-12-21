/// One teacher as stored in the Firestore collection `teachers`.
class Teacher {
  const Teacher({
    required this.id,
    required this.name,
    required this.qualification,
    this.about = '',
    this.subjects = const [],
    this.levels = const [],
    this.rating = 0,
    this.reviews = 0,
    this.experienceYears = 0,
    this.availability = '',
    this.pricePerClass = 0,
    this.status = pending,
  });

  static const pending = 'pending';
  static const approved = 'approved';
  static const rejected = 'rejected';

  final String id;
  final String name;
  final String qualification;
  final String about;
  final List<String> subjects;
  final List<String> levels;
  final double rating;
  final int reviews;
  final int experienceYears;
  final String availability;
  final int pricePerClass;

  /// pending, approved or rejected. Students only see approved teachers.
  final String status;

  bool get isApproved => status == approved;

  /// Lower-case text used by the search box.
  String get searchText =>
      '$name $qualification ${subjects.join(' ')}'.toLowerCase();

  factory Teacher.fromMap(String id, Map<String, dynamic> map) {
    return Teacher(
      id: id,
      name: (map['name'] as String?) ?? '',
      qualification: (map['qualification'] as String?) ?? '',
      about: (map['about'] as String?) ?? '',
      subjects: List<String>.from(map['subjects'] ?? const []),
      levels: List<String>.from(map['levels'] ?? const []),
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      reviews: (map['reviews'] as num?)?.toInt() ?? 0,
      experienceYears: (map['experienceYears'] as num?)?.toInt() ?? 0,
      availability: (map['availability'] as String?) ?? '',
      pricePerClass: (map['pricePerClass'] as num?)?.toInt() ?? 0,
      status: (map['status'] as String?) ?? pending,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'qualification': qualification,
    'about': about,
    'subjects': subjects,
    'levels': levels,
    'rating': rating,
    'reviews': reviews,
    'experienceYears': experienceYears,
    'availability': availability,
    'pricePerClass': pricePerClass,
    'status': status,
  };
}