import 'package:flutter/material.dart';
import 'teacher_subject_projects_page.dart';
import 'upload_excel_page.dart';
import 'poe_input_page.dart'; // ✅ ADDED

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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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

          const SizedBox(height: 10),

          // ✅ ADD POE BUTTON (NEW)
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
                Icon(Icons.add, size: 18, color: Color(0xFF2D6CDF)),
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

          // NAVIGATION
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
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
                Icon(Icons.arrow_forward, size: 16, color: Color(0xFF2D6CDF)),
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

      // APP BAR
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

      // 🔥 FLOATING BUTTON (TOP RIGHT)
      floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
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
          child: const Icon(Icons.upload_file, color: Colors.white),
        ),
      ),

      // BODY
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
              subtitle: "Statistical modeling and predictive analytics.",
              tag: "ANALYTICS",
              icon: Icons.show_chart,
            ),

            buildDepartmentCard(
              context: context,
              title: "Development Engineering",
              subtitle: "Software architecture and system design.",
              tag: "CORE ENG",
              icon: Icons.group,
            ),

            buildDepartmentCard(
              context: context,
              title: "Web Development",
              subtitle: "Full-stack frameworks and UI/UX.",
              tag: "FRONTEND/BACKEND",
              icon: Icons.code,
            ),

            buildDepartmentCard(
              context: context,
              title: "Cryptography and Network Security",
              subtitle: "Cybersecurity and encryption.",
              tag: "SECURITY",
              icon: Icons.security,
            ),
          ],
        ),
      ),
    );
  }
}