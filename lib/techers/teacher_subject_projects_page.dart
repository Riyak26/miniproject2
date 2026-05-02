import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:demo/role_selection_page.dart';
import 'package:demo/techers/GeneratedReportPage.dart';
import 'marks_evaluation_page.dart';
import 'marksheet_page.dart';

class TeacherSubjectProjectsPage extends StatefulWidget {
  final String subject;

  const TeacherSubjectProjectsPage({
    super.key,
    required this.subject,
  });

  @override
  State<TeacherSubjectProjectsPage> createState() =>
      _TeacherSubjectProjectsPageState();
}

class _TeacherSubjectProjectsPageState
    extends State<TeacherSubjectProjectsPage> {
  String searchQuery = "";

  Map<String, bool> approvedStudents = {};

  void openPdf(String url) async {
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("PDF URL is missing")),
      );
      return;
    }

    final Uri pdfUri = Uri.parse(url);

    if (!await launchUrl(
      pdfUri,
      mode: LaunchMode.externalApplication,
    )) {
      throw "Could not open PDF";
    }
  }

  void showStudentDetails(BuildContext context, String uid) async {
    try {
      var doc = await FirebaseFirestore.instance
          .collection("students")
          .doc(uid)
          .get();

      if (!doc.exists) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Student not found")),
        );
        return;
      }

      var data = doc.data()!;

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Student Details"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Name: ${data["fullName"] ?? ""}"),
              Text("Email: ${data["email"] ?? ""}"),
              Text("PRN: ${data["prn"] ?? ""}"),
              Text("Roll No: ${data["rollNumber"] ?? ""}"),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close"),
            )
          ],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  void logout(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const RoleSelectionPage(),
      ),
      (route) => false,
    );
  }

  void openReport(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const GeneratedReportPage(),
      ),
    );
  }

  Widget buildButton(
    String text, {
    Color bgColor = const Color(0xFFEAEAEA),
    Color textColor = Colors.black,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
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
        title: const Text(
          "TrackSphere",
          style: TextStyle(
            color: Color(0xFF2D6CDF),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.black),
            onSelected: (value) {
              if (value == "report") {
                openReport(context);
              } else if (value == "logout") {
                logout(context);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: "report",
                child: Row(
                  children: [
                    Icon(Icons.insert_drive_file,
                        color: Colors.blue),
                    SizedBox(width: 10),
                    Text("Generated Report"),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: "logout",
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 10),
                    Text("Logout"),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            const SizedBox(height: 10),

            const Text(
              "Subject Activity",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              "Manage student submissions and evaluate performance.",
              style: TextStyle(
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 15),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius:
                    BorderRadius.circular(30),
              ),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    searchQuery =
                        value.toLowerCase();
                  });
                },
                decoration:
                    const InputDecoration(
                  icon: Icon(Icons.search),
                  hintText:
                      "Search student name...",
                  border:
                      InputBorder.none,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child:
                  StreamBuilder<QuerySnapshot>(
                stream:
                    FirebaseFirestore.instance
                        .collection(
                            "student_pdfs")
                        .where(
                          "subject",
                          isEqualTo:
                              widget.subject,
                        )
                        .snapshots(),
                builder:
                    (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                      child:
                          CircularProgressIndicator(),
                    );
                  }

                  var docs =
                      snapshot.data!.docs;

                  var filteredDocs =
                      docs.where((doc) {
                    String title =
                        (doc.data()
                                    as Map<String,
                                        dynamic>)[
                                "title"]
                            ?.toString()
                            .toLowerCase() ??
                        "";

                    return title.contains(
                        searchQuery);
                  }).toList();

                  if (filteredDocs
                      .isEmpty) {
                    return const Center(
                      child:
                          Text("No PDFs found"),
                    );
                  }

                  return ListView.builder(
                    itemCount:
                        filteredDocs.length,
                    itemBuilder:
                        (context, index) {
                      var data =
                          filteredDocs[
                              index];

                      var mapData = data
                              .data()
                          as Map<String,
                              dynamic>;

                      String title =
                          mapData["title"]
                                  ?.toString() ??
                              "";

                      String firstLetter =
                          title.isNotEmpty
                              ? title[0]
                                  .toUpperCase()
                              : "?";

                      String rollNo =
                          mapData[
                                      "rollNumber"]
                                  ?.toString() ??
                              "";

                      return Container(
                        margin:
                            const EdgeInsets
                                .only(
                                    bottom:
                                        20),
                        padding:
                            const EdgeInsets
                                .all(20),
                        decoration:
                            BoxDecoration(
                          color:
                              Colors.white,
                          borderRadius:
                              BorderRadius
                                  .circular(
                                      20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors
                                  .black
                                  .withOpacity(
                                      0.05),
                              blurRadius:
                                  20,
                              offset:
                                  const Offset(
                                      0,
                                      10),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width:
                                      50,
                                  height:
                                      50,
                                  alignment:
                                      Alignment
                                          .center,
                                  decoration:
                                      BoxDecoration(
                                    color: Colors
                                        .grey
                                        .shade200,
                                    borderRadius:
                                        BorderRadius.circular(
                                            12),
                                  ),
                                  child:
                                      Text(
                                    firstLetter,
                                    style:
                                        const TextStyle(
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                    width:
                                        15),

                                Expanded(
                                  child:
                                      Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title.isNotEmpty
                                            ? title
                                            : "No Title",
                                        style:
                                            const TextStyle(
                                          fontSize:
                                              18,
                                          fontWeight:
                                              FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(
                                          height:
                                              4),
                                      Text(
                                        mapData["fileName"] ??
                                            "",
                                        style:
                                            const TextStyle(
                                          color:
                                              Colors.black54,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              ],
                            ),

                            const SizedBox(
                                height:
                                    20),

                            Row(
                              children: [
                                buildButton(
                                  "Student Details",
                                  onTap:
                                      () {
                                    if (mapData.containsKey(
                                            "uid") &&
                                        mapData["uid"] !=
                                            null) {
                                      showStudentDetails(
                                        context,
                                        mapData["uid"],
                                      );
                                    }
                                  },
                                ),

                                const SizedBox(
                                    width:
                                        10),

                                buildButton(
                                  "Submission",
                                  bgColor:
                                      const Color(
                                          0xFF2D6CDF),
                                  textColor:
                                      Colors
                                          .white,
                                  onTap:
                                      () {
                                    openPdf(
                                      mapData["pdfUrl"] ??
                                          mapData["url"] ??
                                          "",
                                    );
                                  },
                                ),
                              ],
                            ),

                            const SizedBox(
                                height:
                                    10),

                            Row(
                              children: [
                                buildButton(
                                  "Marks Evaluation",
                                  onTap:
                                      () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (_) =>
                                                MarksEvaluationPage(
                                          subject:
                                              widget.subject,
                                          studentId:
                                              mapData["uid"],
                                        ),
                                      ),
                                    );
                                  },
                                ),

                                const SizedBox(
                                    width:
                                        10),

                                buildButton(
                                  "Marksheet",
                                  onTap:
                                      () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (_) =>
                                                MarksheetPage(
                                          studentId:
                                              mapData["uid"],
                                          subject:
                                              widget.subject,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),

                            const SizedBox(
                                height:
                                    15),

                            GestureDetector(
                              onTap:
                                  () async {
                                bool isApproved =
                                    approvedStudents[
                                            rollNo] ??
                                        false;

                                setState(
                                    () {
                                  approvedStudents[
                                          rollNo] =
                                      !isApproved;
                                });

                                await FirebaseFirestore
                                    .instance
                                    .collection(
                                        "student_pdfs")
                                    .doc(
                                        data.id)
                                    .update({
                                  "approved":
                                      !isApproved,
                                });
                              },
                              child:
                                  Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                        vertical:
                                            12),
                                decoration:
                                    BoxDecoration(
                                  color: (approvedStudents[
                                              rollNo] ??
                                          false)
                                      ? Colors.green
                                      : const Color(
                                              0xFF2D6CDF)
                                          .withOpacity(
                                              0.1),
                                  borderRadius:
                                      BorderRadius.circular(
                                          30),
                                ),
                                child:
                                    Center(
                                  child:
                                      Text(
                                    "✔ Approve",
                                    style:
                                        TextStyle(
                                      color: (approvedStudents[rollNo] ??
                                              false)
                                          ? Colors.white
                                          : const Color(
                                              0xFF2D6CDF),
                                      fontWeight:
                                          FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}