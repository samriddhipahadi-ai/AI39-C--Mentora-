// Firestore collection: "classes"
class ClassModel {
  final String id;
  final String title;
  final String teacherName;
  final String subject;
  final String price;
  final String status; // pending, approved, rejected

  ClassModel({
    required this.id,
    required this.title,
    required this.teacherName,
    required this.subject,
    required this.price,
    this.status = "pending",
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "title": title,
      "teacherName": teacherName,
      "subject": subject,
      "price": price,
      "status": status,
    };
  }

  factory ClassModel.fromMap(Map<String, dynamic> map) {
    return ClassModel(
      id: map["id"] ?? "",
      title: map["title"] ?? "",
      teacherName: map["teacherName"] ?? "",
      subject: map["subject"] ?? "",
      price: (map["price"] ?? "").toString(),
      status: map["status"] ?? "pending",
    );
  }

  ClassModel copyWith({String? status}) {
    return ClassModel(
      id: id,
      title: title,
      teacherName: teacherName,
      subject: subject,
      price: price,
      status: status ?? this.status,
    );
  }
}