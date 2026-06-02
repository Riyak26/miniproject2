import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UploadExcelPage extends StatefulWidget {
  const UploadExcelPage({super.key});

  @override
  State<UploadExcelPage> createState() =>
      _UploadExcelPageState();
}

class _UploadExcelPageState
    extends State<UploadExcelPage> {

  bool isLoading = false;

  String selectedSubject = "Deep Learning";

  final List<String> subjects = [
    "Deep Learning",
    "Advanced Machine Learning",
    "Development Engineering",
    "Web Development",
    "Cryptography and Network Security",
  ];

  Future<void> pickAndUploadPDF() async {

    try {

      setState(() {
        isLoading = true;
      });

      FilePickerResult? result =
          await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );

      if (result == null) {

        setState(() {
          isLoading = false;
        });

        return;
      }

      Uint8List bytes =
          result.files.first.bytes!;

      PdfDocument document =
          PdfDocument(inputBytes: bytes);

      String fullText = "";

      for (int i = 0;
          i < document.pages.count;
          i++) {

        fullText += PdfTextExtractor(document)
            .extractText(
          startPageIndex: i,
          endPageIndex: i,
        );
      }

      document.dispose();

      // SPLIT PDF TEXT
      List<String> lines =
          fullText.split('\n');

      // DELETE OLD STUDENTS OF SAME SUBJECT
      QuerySnapshot oldStudents =
          await FirebaseFirestore.instance
              .collection("students")
              .where(
                "subject",
                isEqualTo: selectedSubject,
              )
              .get();

      for (var doc in oldStudents.docs) {
        await doc.reference.delete();
      }

      int uploadedCount = 0;

      // READ LINES
      for (String line in lines) {

        line = line.trim();

        if (line.isEmpty) continue;

        // REMOVE EXTRA SPACES
        line = line.replaceAll(
          RegExp(r'\s+'),
          ' ',
        );

        // SPLIT LINE
        List<String> parts =
            line.split(' ');

        // MUST HAVE MINIMUM 3 VALUES
        if (parts.length < 3) {
          continue;
        }

        String rollNo = parts[0].trim();

        String prn = parts[1].trim();

        // NAME
        String name =
            parts.sublist(2).join(" ").trim();

        // VALIDATION
        bool validRoll =
            RegExp(r'^\d+$')
                .hasMatch(rollNo);

        bool validPrn =
            RegExp(r'^\d+$')
                .hasMatch(prn);

        if (!validRoll ||
            !validPrn ||
            name.isEmpty) {
          continue;
        }

        // SAVE TO FIRESTORE
        await FirebaseFirestore.instance
            .collection("students")
            .add({

          "rollNo": rollNo,

          "prn": prn,

          "name": name,

          "subject": selectedSubject,

          "createdAt":
              Timestamp.now(),
        });

        uploadedCount++;
      }

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          content: Text(
            "$uploadedCount students uploaded successfully",
          ),
        ),
      );

    } catch (e) {

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          content: Text(
            "Error: $e",
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Upload PDF"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            DropdownButtonFormField<String>(

              value: selectedSubject,

              decoration:
                  const InputDecoration(
                labelText: "Select Subject",
                border:
                    OutlineInputBorder(),
              ),

              items: subjects.map((sub) {

                return DropdownMenuItem(
                  value: sub,
                  child: Text(sub),
                );

              }).toList(),

              onChanged: (value) {

                setState(() {
                  selectedSubject = value!;
                });
              },
            ),

            const SizedBox(height: 30),

            SizedBox(

              width: double.infinity,
              height: 55,

              child: ElevatedButton.icon(

                onPressed: isLoading
                    ? null
                    : pickAndUploadPDF,

                icon: const Icon(
                  Icons.picture_as_pdf,
                ),

                label: Text(
                  isLoading
                      ? "Uploading..."
                      : "Upload Student PDF",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}