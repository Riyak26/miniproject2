import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MarksEvaluationPage extends StatefulWidget {
  final String subject;
  final String studentId;

  const MarksEvaluationPage({
    super.key,
    required this.subject,
    required this.studentId,
  });

  @override
  State<MarksEvaluationPage> createState() =>
      _MarksEvaluationPageState();
}

class _MarksEvaluationPageState extends State<MarksEvaluationPage> {
  String selectedCA = "CA1";

  List<String> coList = [];
  List<TextEditingController> marksControllers = [];

  double total = 0;
  double converted = 0;

  @override
  void initState() {
    super.initState();
    loadCOs();
  }

  Future<void> loadCOs() async {
    var doc = await FirebaseFirestore.instance
        .collection("poe_data")
        .doc(widget.subject)
        .collection("CA")
        .doc(selectedCA)
        .get();

    if (doc.exists) {
      List<String> values =
          List<String>.from(doc.data()?["values"] ?? []);

      setState(() {
        coList = values;
        marksControllers =
            List.generate(values.length, (_) => TextEditingController());
      });
    }
  }

  void calculateMarks() {
    double sum = 0;

    for (var c in marksControllers) {
      double val = double.tryParse(c.text) ?? 0;
      if (val > 5) val = 5;
      sum += val;
    }

    double maxTotal = coList.length * 5;

    setState(() {
      total = sum;
      converted = maxTotal == 0 ? 0 : (sum / maxTotal) * 20;
    });
  }

  Future<void> saveMarks() async {
    List<double> marks = marksControllers
        .map((c) => double.tryParse(c.text) ?? 0)
        .toList();

    await FirebaseFirestore.instance
        .collection("marks")
        .doc(widget.studentId)
        .collection(widget.subject)
        .doc(selectedCA)
        .set({
      "marks": marks,
      "total": total,
      "converted": converted,
      "timestamp": FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Marks saved")),
    );

    Navigator.pop(context);
  }

  @override
  void dispose() {
    for (var c in marksControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.subject} - Marks"),
        backgroundColor: const Color(0xFF2D6CDF),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            /// CA SELECTOR
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: ["CA1", "CA2", "CA3"].map((ca) {
                return ChoiceChip(
                  label: Text(ca),
                  selected: selectedCA == ca,
                  onSelected: (val) {
                    setState(() {
                      selectedCA = ca;
                    });
                    loadCOs();
                  },
                  selectedColor: const Color(0xFF2D6CDF),
                  labelStyle: TextStyle(
                    color: selectedCA == ca
                        ? Colors.white
                        : Colors.black,
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            /// CO + MARK INPUT
            Expanded(
              child: coList.isEmpty
                  ? const Center(child: Text("No CO found"))
                  : ListView.builder(
                      itemCount: coList.length,
                      itemBuilder: (context, index) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text("CO${index + 1}: ${coList[index]}"),
                              ),
                              SizedBox(
                                width: 60,
                                child: TextField(
                                  controller: marksControllers[index],
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) => calculateMarks(),
                                  decoration: const InputDecoration(
                                    hintText: "/5",
                                  ),
                                ),
                              )
                            ],
                          ),
                        );
                      },
                    ),
            ),

            /// TOTAL + CONVERTED
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total"),
                      Text(total.toStringAsFixed(2)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Converted (out of 20)"),
                      Text(converted.toStringAsFixed(2)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// SAVE BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveMarks,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2D6CDF),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text("Save"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}