import 'package:flutter/material.dart';
import 'ca_selection_page.dart';

class StudentSubjectsPage extends StatelessWidget {
  const StudentSubjectsPage({super.key});

  final List<String> subjects = const [
    "Deep Learning",
    "Advanced Machine Learning",
    "Development Engineering",
    "Web Development",
    "Cryptography and Network Security",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Subject"),
        backgroundColor: const Color(0xFF2D6CDF),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: subjects.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CASelectionPage(
                    subject: subjects[index],
                  ),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 15),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                subjects[index],
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          );
        },
      ),
    );
  }
}