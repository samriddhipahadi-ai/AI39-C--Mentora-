// Firestore collection: "students"
class StudentModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String status; // active, blocked

  StudentModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.status = "active",
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "email": email,
      "phone": phone,
      "status": status,
    };
  }

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      id: map["id"] ?? "",
      name: map["name"] ?? "",
      email: map["email"] ?? "",
      phone: map["phone"] ?? "",
      status: map["status"] ?? "active",
    );
  }

  StudentModel copyWith({String? status}) {
    return StudentModel(
      id: id,
      name: name,
      email: email,
      phone: phone,
      status: status ?? this.status,
    );
  }
}