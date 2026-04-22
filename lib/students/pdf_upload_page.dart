import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:demo/techers/GeneratedReportPage.dart';
import 'package:demo/role_selection_page.dart';
import 'package:demo/students/StudentSubjectsPage.dart';

class PdfUploadPage extends StatefulWidget {
  final String subject;

  const PdfUploadPage({super.key, required this.subject});

  @override
  State<PdfUploadPage> createState() => _PdfUploadPageState();
}

class _PdfUploadPageState extends State<PdfUploadPage> {
  File? selectedFile;
  Uint8List? webFileBytes;
  String? fileName;

  final TextEditingController titleController = TextEditingController();

  bool showLaptopActivities = false;
  String? selectedCA;

  // ✅ ADDED
  DateTime? givenDate;
  DateTime? submissionDate;
  bool isDeadlinePassed = false;

  // ✅ UPDATED FUNCTION (FIX APPLIED HERE)
  Future<void> loadDates() async {
    if (selectedCA == null) return;

    var doc = await FirebaseFirestore.instance
        .collection("poe_data")
        .doc(widget.subject)
        .collection("CA")
        .doc(selectedCA)
        .get();

    if (doc.exists) {
      var data = doc.data()!;

      Timestamp? given = data["givenDate"];
      Timestamp? submit = data["submissionDate"];

      setState(() {
        givenDate = given?.toDate();

        if (submit != null) {
          DateTime raw = submit.toDate();

          // ✅ FIX: SET DEADLINE TO END OF DAY
          submissionDate = DateTime(
            raw.year,
            raw.month,
            raw.day,
            23,
            59,
            59,
          );

          isDeadlinePassed = DateTime.now().isAfter(submissionDate!);
        }
      });
    }
  }

  Future<String?> uploadPdfToCloudinary() async {
    const cloudName = "dilayeyx7";
    const uploadPreset = "student_upload";

    final uri =
        Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/raw/upload");

    var request = http.MultipartRequest("POST", uri);
    request.fields['upload_preset'] = uploadPreset;

    if (kIsWeb && webFileBytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          webFileBytes!,
          filename: fileName!,
        ),
      );
    } else if (selectedFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          selectedFile!.path,
        ),
      );
    }

    var response = await request.send();
    var responseBody = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      var jsonData = jsonDecode(responseBody);
      return jsonData["secure_url"];
    }

    return null;
  }

  Future<void> pickPdf() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null) {
      setState(() {
        fileName = result.files.single.name;

        if (kIsWeb) {
          webFileBytes = result.files.single.bytes;
        } else {
          selectedFile = File(result.files.single.path!);
        }
      });
    }
  }

  void submitDocument() async {
    // ✅ BLOCK AFTER DEADLINE
    if (isDeadlinePassed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Deadline is over")),
      );
      return;
    }

    if ((selectedFile == null && webFileBytes == null) ||
        titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Select PDF and enter title")),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    final pdfUrl = await uploadPdfToCloudinary();

    if (pdfUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Upload failed")),
      );
      return;
    }

    String rollNumber = "";
    var studentDoc = await FirebaseFirestore.instance
        .collection("students")
        .doc(user!.uid)
        .get();

    if (studentDoc.exists) {
      var studentData = studentDoc.data()!;
      rollNumber = studentData["rollNumber"]?.toString() ?? "";
    }

    await FirebaseFirestore.instance.collection("student_pdfs").add({
      "title": titleController.text,
      "fileName": fileName,
      "subject": widget.subject,
      "ca": selectedCA,
      "uploadedBy": user.uid,
      "uid": user.uid,
      "rollNumber": rollNumber,
      "pdfUrl": pdfUrl,
      "url": pdfUrl,
      "approved": false,
      "createdAt": Timestamp.now(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("PDF Uploaded")),
    );

    titleController.clear();

    setState(() {
      selectedFile = null;
      webFileBytes = null;
      fileName = null;
    });
  }

  void logout() async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const RoleSelectionPage(),
      ),
      (route) => false,
    );
  }

  Widget buildCAButton(String ca) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCA = ca;
        });
        loadDates(); // ✅ LOAD DATES
      },
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: selectedCA == ca ? Colors.blue.shade100 : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Text(
          ca,
          style: const TextStyle(fontSize: 15),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        title: Text(widget.subject),
        backgroundColor: Colors.white,
        elevation: 1,
        foregroundColor: Colors.black,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == "report") {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const GeneratedReportPage(),
                  ),
                );
              } else if (value == "marksheet") {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const StudentSubjectsPage(),
                  ),
                );
              } else if (value == "logout") {
                logout();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: "report",
                child: Row(
                  children: const [
                    Icon(Icons.description, color: Colors.blue),
                    SizedBox(width: 10),
                    Text("Generated Report"),
                  ],
                ),
              ),
              PopupMenuItem(
                value: "marksheet",
                child: Row(
                  children: const [
                    Icon(Icons.school, color: Colors.green),
                    SizedBox(width: 10),
                    Text("Marksheet"),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: "logout",
                child: Row(
                  children: const [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 10),
                    Text("Logout"),
                  ],
                ),
              ),
            ],
          )
        ],
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [

              GestureDetector(
                onTap: () {
                  setState(() {
                    showLaptopActivities = !showLaptopActivities;
                  });
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Activities",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Icon(
                        showLaptopActivities
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                      )
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 10),

              if (showLaptopActivities)
                Column(
                  children: [
                    buildCAButton("CA1"),
                    buildCAButton("CA2"),
                    buildCAButton("CA3"),
                  ],
                ),

              const SizedBox(height: 20),

              if (selectedCA != null) ...[
                Text(
                  "$selectedCA Activity",
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                if (givenDate != null && submissionDate != null)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDeadlinePassed
                          ? Colors.red.shade100
                          : Colors.green.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Given: ${givenDate.toString().split(' ')[0]}"),
                        Text("Deadline: ${submissionDate.toString().split(' ')[0]}"),
                        if (isDeadlinePassed)
                          const Text(
                            "Deadline Passed",
                            style: TextStyle(color: Colors.red),
                          ),
                      ],
                    ),
                  ),

                const SizedBox(height: 10),

                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    hintText: "Activity Title",
                    filled: true,
                    fillColor: Colors.grey.shade200,
                    prefixIcon: const Icon(Icons.title),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                GestureDetector(
                  onTap: pickPdf,
                  child: Container(
                    height: 180,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.picture_as_pdf,
                            size: 50, color: Colors.blue),
                        const SizedBox(height: 10),
                        Text(
                          fileName ??
                              "Click to select or drag & drop PDF",
                          textAlign: TextAlign.center,
                          style:
                              const TextStyle(color: Colors.black54),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          "PDF files (max. 25MB)",
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: isDeadlinePassed ? null : submitDocument,
                    icon: const Icon(Icons.arrow_forward,
                        color: Colors.white),
                    label: const Text(
                      "Submit Activity",
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }
}