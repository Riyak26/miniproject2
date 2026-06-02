import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF2D6CDF)),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              color: Colors.black54,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 15),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PdfUploadPage(subject: title),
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
                Icon(Icons.arrow_forward,
                    size: 16, color: Color(0xFF2D6CDF)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void openMessages(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MessagePage(),
      ),
    );
  }

  Future<int> getNotificationCount() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 0;

    int count = 0;

    QuerySnapshot caData = await FirebaseFirestore.instance
        .collectionGroup("CA")
        .get();

    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);

    for (var doc in caData.docs) {
      var data = doc.data() as Map<String, dynamic>;

      if (data["submissionDate"] == null) continue;

      DateTime deadline =
          (data["submissionDate"] as Timestamp).toDate();

      DateTime due =
          DateTime(deadline.year, deadline.month, deadline.day);

      int daysLeft = due.difference(today).inDays;

      if (daysLeft == 1) {
        String subject =
            doc.reference.parent.parent!.id;
        String ca = doc.id;

        QuerySnapshot uploaded =
            await FirebaseFirestore.instance
                .collection("student_pdfs")
                .where("uploadedBy",
                    isEqualTo: user.uid)
                .where("subject",
                    isEqualTo: subject)
                .where("ca", isEqualTo: ca)
                .get();

        if (uploaded.docs.isEmpty) {
          count++;
        }
      }
    }

    return count;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,

        leading: FutureBuilder<int>(
          future: getNotificationCount(),
          builder: (context, snapshot) {
            int count = snapshot.data ?? 0;

            return Stack(
              children: [
                IconButton(
                  onPressed: () => openMessages(context),
                  icon: const Icon(
                    Icons.message,
                    color: Color(0xFF2D6CDF),
                  ),
                ),
                if (count > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding:
                          const EdgeInsets.all(4),
                      decoration:
                          const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        "$count",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),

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
              title:
                  "Cryptography and Network Security",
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

class MessagePage extends StatelessWidget {
  const MessagePage({super.key});

  Widget messageTile(
    String subject,
    String ca,
    String rejectionReason,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              CircleAvatar(
                backgroundColor: Color(0xFF2D6CDF),
                child: Icon(
                  Icons.notifications,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 15),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            subject,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            "$ca remaining.\nDeadline tomorrow.",
          ),

          // ✅ REJECTION MESSAGE ADDED HERE
          if (rejectionReason.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.red),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Rejection Reason:",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(rejectionReason),
                ],
              ),
            ),
          ]
        ],
      ),
    );
  }

  Future<List<Map<String, String>>> getMessages() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return [];

    List<Map<String, String>> msgs = [];

    QuerySnapshot caData =
        await FirebaseFirestore.instance.collectionGroup("CA").get();

    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);

    for (var doc in caData.docs) {
      var data = doc.data() as Map<String, dynamic>;

      if (data["submissionDate"] == null) continue;

      DateTime deadline =
          (data["submissionDate"] as Timestamp).toDate();

      DateTime due =
          DateTime(deadline.year, deadline.month, deadline.day);

      int daysLeft = due.difference(today).inDays;

      if (daysLeft == 1) {
        String subject = doc.reference.parent.parent!.id;
        String ca = doc.id;

        QuerySnapshot uploaded = await FirebaseFirestore.instance
            .collection("student_pdfs")
            .where("uploadedBy", isEqualTo: user.uid)
            .where("subject", isEqualTo: subject)
            .where("ca", isEqualTo: ca)
            .get();

        if (uploaded.docs.isEmpty) {
          msgs.add({
            "subject": subject,
            "ca": ca,
            "rejectionReason": "", // default empty
          });
        }
      }
    }

    // ✅ NOW ALSO CHECK REJECTIONS FROM student_pdfs
    QuerySnapshot rejected = await FirebaseFirestore.instance
        .collection("student_pdfs")
        .where("uploadedBy", isEqualTo: user.uid)
        .where("approved", isEqualTo: false)
        .get();

    for (var doc in rejected.docs) {
      var data = doc.data() as Map<String, dynamic>;

      String reason = data["rejectionReason"] ?? "";

      if (reason.isNotEmpty) {
        msgs.add({
          "subject": data["subject"] ?? "",
          "ca": data["ca"] ?? "",
          "rejectionReason": reason,
        });
      }
    }

    return msgs;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text("Messages"),
        backgroundColor: const Color(0xFF2D6CDF),
      ),
      body: FutureBuilder<List<Map<String, String>>>(
        future: getMessages(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                "No Messages",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(20),
            child: ListView(
              children: snapshot.data!
                  .map(
                    (e) => messageTile(
                      e["subject"]!,
                      e["ca"]!,
                      e["rejectionReason"] ?? "",
                    ),
                  )
                  .toList(),
            ),
          );
        },
      ),
    );
  }
}