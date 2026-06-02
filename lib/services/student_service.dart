import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student_model.dart';

class StudentService {

  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // ================= ADD STUDENT =================

  static Future<void> addStudent(
      StudentModel student) async {

    await _firestore
        .collection("students")
        .add(student.toMap());
  }

  // ================= GET STUDENTS =================

  static Stream<QuerySnapshot> getStudents(
      String subject) {

    return _firestore
        .collection("students")
        .where("subject", isEqualTo: subject)
        .snapshots();
  }

  // ================= DELETE STUDENT =================

  static Future<void> deleteStudent(
      String docId) async {

    await _firestore
        .collection("students")
        .doc(docId)
        .delete();
  }
}