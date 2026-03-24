import 'package:flutter/material.dart';
import 'pdf_upload_page.dart';

class StudentHomePage extends StatelessWidget {
  const StudentHomePage({super.key});

  Widget buildCard({
    required BuildContext context,
    required String title,
    required String description,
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

          // DESCRIPTION
          Text(
            description,
            style: const TextStyle(
              color: Colors.black54,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 15),

          // CONTINUE LEARNING
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      PdfUploadPage(subject: title),
                ),
              );
            },
            child: const Row(
              children: [
                Text(
                  "Continue Learning",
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

      // CLEAN APPBAR (NO ICONS)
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

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [

            const SizedBox(height: 10),

            const Text(
              "Select Your Subject",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              "Choose a course to view your current academic progress and marksheets.",
              style: TextStyle(
                color: Colors.black54,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 25),

            buildCard(
              context: context,
              title: "Development Engineering",
              description:
                  "Integrate engineering principles with social science to create sustainable solutions for developing communities.",
              icon: Icons.engineering,
            ),

            buildCard(
              context: context,
              title: "Web Development",
              description:
                  "Modern frontend and backend architectures, focusing on scalable web applications.",
              icon: Icons.code,
            ),

            buildCard(
              context: context,
              title: "Advanced Machine Learning",
              description:
                  "Statistical modeling, reinforcement learning, and neural network optimization.",
              icon: Icons.psychology,
            ),

            buildCard(
              context: context,
              title: "Cryptography and Network Security",
              description:
                  "Foundational protocols, encryption standards, and defensive cybersecurity strategies.",
              icon: Icons.security,
            ),

            buildCard(
              context: context,
              title: "Deep Learning",
              description:
                  "Convolutional and recurrent neural networks for complex data processing.",
              icon: Icons.memory,
            ),
          ],
        ),
      ),
    );
  }
}