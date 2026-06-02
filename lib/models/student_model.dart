class StudentModel {
  final String rollNo;
  final String prn;
  final String name;
  final String subject;

  StudentModel({
    required this.rollNo,
    required this.prn,
    required this.name,
    required this.subject,
  });

  Map<String, dynamic> toMap() {
    return {
      "rollNo": rollNo,
      "prn": prn,
      "name": name,
      "subject": subject,
    };
  }

  factory StudentModel.fromMap(
      Map<String, dynamic> map) {
    return StudentModel(
      rollNo: map["rollNo"] ?? "",
      prn: map["prn"] ?? "",
      name: map["name"] ?? "",
      subject: map["subject"] ?? "",
    );
  }
}