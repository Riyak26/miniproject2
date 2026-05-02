// =============================
// subject_report_page.dart
// CREATE NEW FILE
// =============================

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SubjectReportPage extends StatelessWidget {
  final String subject;

  const SubjectReportPage({
    super.key,
    required this.subject,
  });

  final int totalStudents = 69;

  Future<Map<String, int>> getCounts(String ca) async {
    int submitted = 0;
    int pending = 0;
    int absent = 0;

    QuerySnapshot uploads =
        await FirebaseFirestore.instance
            .collection("student_pdfs")
            .where("subject", isEqualTo: subject)
            .where("ca", isEqualTo: ca)
            .get();

    submitted = uploads.docs.length;

    DocumentSnapshot caDoc =
        await FirebaseFirestore.instance
            .collection("poe_data")
            .doc(subject)
            .collection("CA")
            .doc(ca)
            .get();

    if (caDoc.exists) {
      DateTime deadline =
          (caDoc["submissionDate"] as Timestamp)
              .toDate();

      if (DateTime.now().isAfter(deadline)) {
        absent = totalStudents - submitted;
      } else {
        pending = totalStudents - submitted;
      }
    } else {
      pending = totalStudents - submitted;
    }

    return {
      "submitted": submitted,
      "pending": pending,
      "absent": absent,
    };
  }

  Widget countBox(String text, int value, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(5),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              "$value",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(text),
          ],
        ),
      ),
    );
  }

  Widget buildCA(String ca) {
    return FutureBuilder<Map<String, int>>(
      future: getCounts(ca),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const CircularProgressIndicator();
        }

        var data = snapshot.data!;

        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [

              Text(
                ca,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              Row(
                children: [
                  countBox(
                    "Submitted",
                    data["submitted"]!,
                    Colors.green,
                  ),
                  countBox(
                    "Pending",
                    data["pending"]!,
                    Colors.orange,
                  ),
                  countBox(
                    "Absent",
                    data["absent"]!,
                    Colors.red,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        title: Text(subject),
        backgroundColor: const Color(0xFF2D6CDF),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Text(
                "Total Students : 69",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 20),

            buildCA("CA1"),
            buildCA("CA2"),
            buildCA("CA3"),
          ],
        ),
      ),
    );
  }
}