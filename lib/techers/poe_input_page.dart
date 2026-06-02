import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PoeInputPage extends StatefulWidget {
  final String subject;

  const PoeInputPage({super.key, required this.subject});

  @override
  State<PoeInputPage> createState() => _PoeInputPageState();
}

class _PoeInputPageState extends State<PoeInputPage> {
  List<TextEditingController> controllers = [];

  String selectedCA = "CA1";

  // ✅ ADDED
  DateTime? givenDate;
  DateTime? submissionDate;

  @override
  void initState() {
    super.initState();
    addColumn();
  }

  void addColumn() {
    if (controllers.length < 25) {
      setState(() {
        controllers.add(TextEditingController());
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Maximum 25 columns allowed")),
      );
    }
  }

  void resetFieldsForNewCA() {
    for (var c in controllers) {
      c.dispose();
    }
    controllers.clear();
    addColumn();
  }

  // ✅ ADDED
  Future<void> pickGivenDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => givenDate = picked);
    }
  }

  // ✅ ADDED
  Future<void> pickSubmissionDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => submissionDate = picked);
    }
  }

  Future<void> saveToFirestore() async {
    List<String> values = controllers
        .map((c) => c.text.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    await FirebaseFirestore.instance
        .collection("poe_data")
        .doc(widget.subject)
        .collection("CA")
        .doc(selectedCA)
        .set({
      "values": values,

      // ✅ ADDED
      "startDate":
          givenDate != null ? Timestamp.fromDate(givenDate!) : null,
      "submissionDate":
          submissionDate != null ? Timestamp.fromDate(submissionDate!) : null,

      "timestamp": FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("$selectedCA saved successfully")),
    );
  }

  @override
  void dispose() {
    for (var c in controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.subject} - POE"),
        backgroundColor: const Color.fromARGB(255, 90, 145, 247),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: ["CA1", "CA2", "CA3"].map((ca) {
                return ChoiceChip(
                  label: Text(ca),
                  selected: selectedCA == ca,
                  onSelected: (selected) {
                    setState(() {
                      selectedCA = ca;
                      resetFieldsForNewCA();
                    });
                  },
                  selectedColor: const Color(0xFF2D6CDF),
                  labelStyle: TextStyle(
                    color: selectedCA == ca ? Colors.white : Colors.black,
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: controllers.length,
                itemBuilder: (context, index) {
                  return Container(
                    width: 70,
                    margin: const EdgeInsets.only(right: 10),
                    child: TextField(
                      controller: controllers[index],
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        hintText: "CO",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: addColumn,
              icon: const Icon(Icons.add),
              label: const Text("Add Column"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 84, 140, 243),
              ),
            ),

            // ✅ ADDED DATE UI
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: pickGivenDate,
                    child: Text(
                      givenDate == null
                          ? "Select Given Date"
                          : "Given: ${givenDate.toString().split(' ')[0]}",
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: pickSubmissionDate,
                    child: Text(
                      submissionDate == null
                          ? "Select Deadline"
                          : "Deadline: ${submissionDate.toString().split(' ')[0]}",
                    ),
                  ),
                ),
              ],
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveToFirestore,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 87, 139, 241),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text(
                  "Save",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}