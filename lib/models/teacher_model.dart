class TeacherModel {
  TeacherModel({
    required this.id,
    required this.name,
    required this.email,
    required this.subject,
    required this.qualification,
    required this.experience,
    required this.status,
  });

  final String id;
  final String name;
  final String email;
  final String subject;
  final String qualification;
  final String experience;

  /// "pending", "approved" or "rejected".
  final String status;

  static String _text(dynamic value) =>
      value == null ? '' : value.toString().trim();

  factory TeacherModel.fromMap(Map<String, dynamic> map) {
    // Subjects can be saved as a list or as plain text.
    final rawSubjects = map['subjects'] ?? map['subject'];
    final subject = rawSubjects is List
        ? rawSubjects.map((e) => e.toString()).join(', ')
        : _text(rawSubjects);

    // Experience can be saved as text or as a number of years.
    var experience = _text(map['experience']);
    if (experience.isEmpty) {
      final years = map['experienceYears'];
      if (years != null && _text(years).isNotEmpty) {
        experience = _text(years) == '1' ? '1 year' : '${_text(years)} years';
      }
    }

    // Teachers without a status wait for the admin to check them.
    var status = _text(map['status']).toLowerCase();
    if (status != 'approved' && status != 'rejected') {
      status = 'pending';
    }

    return TeacherModel(
      id: _text(map['id']),
      name: _text(map['name']),
      email: _text(map['email']),
      subject: subject,
      qualification: _text(map['qualification']),
      experience: experience,
      status: status,
    );
  }
}