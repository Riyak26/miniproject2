import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:demo/techers/marksheet_page.dart';

class CASelectionPage extends StatelessWidget {
  final String subject;

  const CASelectionPage({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    final studentId = FirebaseAuth.instance.currentUser!.uid;

    List<String> caList = ["CA1", "CA2", "CA3"];

    return Scaffold(
      appBar: AppBar(
        title: Text("$subject - Select CA"),
        backgroundColor: const Color(0xFF2D6CDF),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: caList.length,
        itemBuilder: (context, index) {
          String ca = caList[index];

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MarksheetPage(
                    studentId: studentId,
                    subject: subject,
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
                ca,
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