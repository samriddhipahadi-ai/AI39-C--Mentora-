// One teacher as the admin sees them (Firestore collection "teachers").
// The real documents have "subjects" (a list) and "experienceYears" (a number),
// so fromMap turns them into simple text for the admin screen.
class TeacherModel {
  final String id;
  final String name;
  final String email;
  final String subject;
  final String qualification;
  final String experience;
  final String status; // pending, approved, rejected

  TeacherModel({
    required this.id,
    required this.name,
    required this.email,
    required this.subject,
    required this.qualification,
    required this.experience,
    this.status = "pending",
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "email": email,
      "subject": subject,
      "qualification": qualification,
      "experience": experience,
      "status": status,
    };
  }

  factory TeacherModel.fromMap(Map<String, dynamic> map) {
    final subjects = map["subjects"];
    final subjectText = subjects is List
        ? subjects.join(", ")
        : (map["subject"] ?? "").toString();

    final years = map["experienceYears"];
    final experienceText = years is num
        ? "${years.toInt()} years"
        : (map["experience"] ?? "").toString();

    return TeacherModel(
      id: (map["id"] ?? "").toString(),
      name: (map["name"] ?? "").toString(),
      email: (map["email"] ?? "").toString(),
      subject: subjectText,
      qualification: (map["qualification"] ?? "").toString(),
      experience: experienceText,
      status: (map["status"] ?? "pending").toString(),
    );
  }

  TeacherModel copyWith({String? status}) {
    return TeacherModel(
      id: id,
      name: name,
      email: email,
      subject: subject,
      qualification: qualification,
      experience: experience,
      status: status ?? this.status,
    );
  }
}