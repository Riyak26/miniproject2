import 'dart:typed_data'; // ✅ changed
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class UploadExcelPage extends StatefulWidget {
  const UploadExcelPage({super.key});

  @override
  State<UploadExcelPage> createState() => _UploadExcelPageState();
}

class _UploadExcelPageState extends State<UploadExcelPage> {
  Uint8List? fileBytes; // ✅ changed
  String? fileName;     // ✅ added
  bool isLoading = false;

  // 🔹 PICK FILE
  Future<void> pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'xls'],
      withData: true, // ✅ IMPORTANT
    );

    if (result != null) {
      setState(() {
        fileBytes = result.files.single.bytes; // ✅ FIX
        fileName = result.files.single.name;   // ✅ FIX
      });
    }
  }

  // 🔹 FAKE UPLOAD
  Future<void> uploadFile() async {
    if (fileBytes == null) { // ✅ changed
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select an Excel file")),
      );
      return;
    }

    setState(() => isLoading = true);

    await Future.delayed(const Duration(seconds: 2));

    setState(() => isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Upload Successful")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Upload Excel",
          style: TextStyle(
            color: Color(0xFF2D6CDF),
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            const SizedBox(height: 30),

            const Text(
              "Upload Student Excel Sheet",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              "Select an Excel file to upload student data or marks.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),

            const SizedBox(height: 40),

            // 🔥 UPLOAD CARD
            GestureDetector(
              onTap: pickFile,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade300),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [

                    const Icon(
                      Icons.upload_file,
                      size: 50,
                      color: Color(0xFF2D6CDF),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      "Tap to select Excel file",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      "Supported formats: .xls, .xlsx",
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            // 📄 FILE PREVIEW
            if (fileName != null) // ✅ changed
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.insert_drive_file, color: Colors.green),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        fileName!, // ✅ FIX
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        setState(() {
                          fileBytes = null;
                          fileName = null;
                        });
                      },
                    )
                  ],
                ),
              ),

            const Spacer(),

            // 🚀 UPLOAD BUTTON
            isLoading
                ? const CircularProgressIndicator()
                : SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: uploadFile,
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF2D6CDF),
                              Color(0xFF1B4DB1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Center(
                          child: Text(
                            "Upload File",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}