import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:demo/students/student_home.dart';

class StudentDetailsPage extends StatefulWidget {
  const StudentDetailsPage({super.key});

  @override
  State<StudentDetailsPage> createState() => _StudentDetailsPageState();
}

class _StudentDetailsPageState extends State<StudentDetailsPage> {

  final fullNameController = TextEditingController();
  final prnController = TextEditingController();
  final rollController = TextEditingController();
  final phoneController = TextEditingController(); // ✅ NEW

  bool isLoading = false;

  String selectedYear = "Select Year";

  Future<void> saveDetails() async {

    if (fullNameController.text.isEmpty ||
        prnController.text.isEmpty ||
        rollController.text.isEmpty ||
        phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fill all fields")),
      );
      return;
    }

    // Optional phone validation
    if (phoneController.text.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter valid 10-digit phone number")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;

      await FirebaseFirestore.instance
          .collection('students')
          .doc(user!.uid)
          .set({
        'fullName': fullNameController.text.trim(),
        'prn': prnController.text.trim(),
        'rollNumber': rollController.text.trim(),
        'phone': phoneController.text.trim(), // ✅ NEW
        'email': user.email,
        'uid': user.uid,
        'createdAt': Timestamp.now(),
      });

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const StudentHomePage(),
        ),
      );

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  bool get isThirdYear => selectedYear == "3rd Year";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "TrackSphere",
          style: TextStyle(
            color: Color(0xFF2D6CDF),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,

        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedYear,
                items: const [
                  DropdownMenuItem(
                    value: "Select Year",
                    child: Text("Select Year"),
                  ),
                  DropdownMenuItem(
                    value: "1st Year",
                    child: Text("1st Year"),
                  ),
                  DropdownMenuItem(
                    value: "2nd Year",
                    child: Text("2nd Year"),
                  ),
                  DropdownMenuItem(
                    value: "3rd Year",
                    child: Text("3rd Year"),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedYear = value!;
                  });
                },
              ),
            ),
          )
        ],
      ),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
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

                const SizedBox(height: 10),

                const Center(
                  child: Text(
                    "Student Information",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                const Center(
                  child: Text(
                    "Please provide your academic credentials to synchronize your profile.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black54,
                      height: 1.5,
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // FULL NAME
                const Text("Full Name"),
                const SizedBox(height: 10),
                TextField(
                  controller: fullNameController,
                  enabled: isThirdYear,
                  decoration: InputDecoration(
                    hintText: "Johnathan Doe",
                    filled: true,
                    fillColor: Colors.grey.shade200,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ROLL NUMBER
                const Text("Roll Number"),
                const SizedBox(height: 10),
                TextField(
                  controller: rollController,
                  enabled: isThirdYear,
                  decoration: InputDecoration(
                    hintText: "e.g. 2024-CS-042",
                    filled: true,
                    fillColor: Colors.grey.shade200,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // PRN
                const Text("PRN Number"),
                const SizedBox(height: 10),
                TextField(
                  controller: prnController,
                  enabled: isThirdYear,
                  decoration: InputDecoration(
                    hintText: "Permanent Registration Number",
                    filled: true,
                    fillColor: Colors.grey.shade200,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // PHONE NUMBER ✅ NEW FIELD
                const Text("Phone Number"),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  enabled: isThirdYear,
                  decoration: InputDecoration(
                    hintText: "e.g. 9876543210",
                    filled: true,
                    fillColor: Colors.grey.shade200,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // BUTTON
                isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: isThirdYear ? saveDetails : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2D6CDF),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: const Text(
                            "Submit →",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}