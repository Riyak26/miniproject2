import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'teacher_subject_projects_page.dart';
import 'upload_excel_page.dart';
import 'poe_input_page.dart';

// ====================== TOTAL STUDENTS ======================
const int totalStudents = 69;

// ====================== TEACHER HOME PAGE ======================
class TeacherHomePage extends StatelessWidget {
  const TeacherHomePage({super.key});

  Widget buildDepartmentCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String tag,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ICON
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF2D6CDF)),
          ),

          const SizedBox(height: 20),

          // TITLE
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          // SUBTITLE
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.black54,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 10),

          // TAG
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SubjectCountPage(subject: title),
                ),
              );
            },
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF2D6CDF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                tag,
                style: const TextStyle(
                  color: Color(0xFF2D6CDF),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // ADD CO
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PoeInputPage(subject: title),
                ),
              );
            },
            child: const Row(
              children: [
                Icon(Icons.add,
                    size: 18, color: Color(0xFF2D6CDF)),
                SizedBox(width: 5),
                Text(
                  "Add CO",
                  style: TextStyle(
                    color: Color(0xFF2D6CDF),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          // EXPLORE
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      TeacherSubjectProjectsPage(subject: title),
                ),
              );
            },
            child: const Row(
              children: [
                Text(
                  "Explore",
                  style: TextStyle(
                    color: Color(0xFF2D6CDF),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 5),
                Icon(Icons.arrow_forward,
                    size: 16,
                    color: Color(0xFF2D6CDF)),
              ],
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: const Text(
          "TrackSphere",
          style: TextStyle(
            color: Color(0xFF2D6CDF),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      floatingActionButtonLocation:
          FloatingActionButtonLocation.endTop,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(top: 80, right: 10),
        child: FloatingActionButton(
          backgroundColor: const Color(0xFF2D6CDF),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const UploadExcelPage(),
              ),
            );
          },
          child: const Icon(Icons.upload_file,
              color: Colors.white),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [

            const SizedBox(height: 10),

            const Text(
              "Academic Departments",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              "Choose a department to manage subjects and student projects.",
              style: TextStyle(
                color: Colors.black54,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 25),

            buildDepartmentCard(
              context: context,
              title: "Deep Learning",
              subtitle:
                  "Neural networks, computer vision, and NLP research.",
              tag: "RESEARCH TRACK",
              icon: Icons.psychology,
            ),

            buildDepartmentCard(
              context: context,
              title: "Advanced Machine Learning",
              subtitle:
                  "Statistical modeling and predictive analytics.",
              tag: "ANALYTICS",
              icon: Icons.show_chart,
            ),

            buildDepartmentCard(
              context: context,
              title: "Development Engineering",
              subtitle:
                  "Software architecture and system design.",
              tag: "CORE ENG",
              icon: Icons.group,
            ),

            buildDepartmentCard(
              context: context,
              title: "Web Development",
              subtitle:
                  "Full-stack frameworks and UI/UX.",
              tag: "FRONTEND/BACKEND",
              icon: Icons.code,
            ),

            buildDepartmentCard(
              context: context,
              title:
                  "Cryptography and Network Security",
              subtitle:
                  "Cybersecurity and encryption.",
              tag: "SECURITY",
              icon: Icons.security,
            ),
          ],
        ),
      ),
    );
  }
}

// ====================== COUNT PAGE ======================
class SubjectCountPage extends StatelessWidget {
  final String subject;

  const SubjectCountPage({
    super.key,
    required this.subject,
  });

  Widget statusBox(String title, int count, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text(
            "$count",
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(title),
        ],
      ),
    );
  }

  Widget caCard(
      String ca,
      int submitted,
      int pending,
      int absent) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withOpacity(0.05),
            blurRadius: 15,
          )
        ],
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
              Expanded(
                child: statusBox(
                  "Submitted",
                  submitted,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: statusBox(
                  "Pending",
                  pending,
                  Colors.orange,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: statusBox(
                  "Absent",
                  absent,
                  Colors.red,
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Map<String, Map<String, int>> calculateCounts(QuerySnapshot snapshot) {
  Map<String, Map<String, int>> result = {
    "CA1": {
      "submitted": 0,
      "pending": 0,
      "absent": totalStudents,
    },
    "CA2": {
      "submitted": 0,
      "pending": 0,
      "absent": totalStudents,
    },
    "CA3": {
      "submitted": 0,
      "pending": 0,
      "absent": totalStudents,
    },
  };

  // duplicate roll no avoid
  Map<String, Set<String>> countedRolls = {
    "CA1": <String>{},
    "CA2": <String>{},
    "CA3": <String>{},
  };

  for (var doc in snapshot.docs) {
    var data = doc.data() as Map<String, dynamic>;

    String dbSubject =
        (data["subject"] ?? "").toString().trim();

    String ca =
        (data["ca"] ?? "").toString().trim().toUpperCase();

    String rollNo =
        (data["rollNumber"] ?? "").toString().trim();

    // only selected subject
    if (dbSubject != subject) continue;

    // only CA1 CA2 CA3
    if (!result.containsKey(ca)) continue;

    // empty roll no ignore
    if (rollNo.isEmpty) continue;

    // duplicate same student ignore
    if (countedRolls[ca]!.contains(rollNo)) continue;

    countedRolls[ca]!.add(rollNo);

    bool isApproved = data["approved"] == true;

    if (isApproved) {
      result[ca]!["submitted"] =
          result[ca]!["submitted"]! + 1;
    } else {
      result[ca]!["pending"] =
          result[ca]!["pending"]! + 1;
    }
  }

  // absent count
  for (String ca in result.keys) {
    int submitted = result[ca]!["submitted"]!;
    int pending = result[ca]!["pending"]!;

    result[ca]!["absent"] =
        totalStudents - submitted - pending;
  }

  return result;
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF4F6FA),

      appBar: AppBar(
        title: Text(subject),
        backgroundColor:
            const Color(0xFF2D6CDF),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("student_pdfs")
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          var counts =
              calculateCounts(snapshot.data!);

          return Padding(
            padding:
                const EdgeInsets.all(20),
            child: ListView(
              children: [
                caCard(
                  "CA1",
                  counts["CA1"]![
                      "submitted"]!,
                  counts["CA1"]![
                      "pending"]!,
                  counts["CA1"]![
                      "absent"]!,
                ),
                caCard(
                  "CA2",
                  counts["CA2"]![
                      "submitted"]!,
                  counts["CA2"]![
                      "pending"]!,
                  counts["CA2"]![
                      "absent"]!,
                ),
                caCard(
                  "CA3",
                  counts["CA3"]![
                      "submitted"]!,
                  counts["CA3"]![
                      "pending"]!,
                  counts["CA3"]![
                      "absent"]!,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}