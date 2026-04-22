import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MarksheetPage extends StatefulWidget {
  final String studentId;
  final String subject;

  const MarksheetPage({
    super.key,
    required this.studentId,
    required this.subject,
  });

  @override
  State<MarksheetPage> createState() => _MarksheetPageState();
}

class _MarksheetPageState extends State<MarksheetPage> {
  String selectedCA = "CA1";

  List<String> coList = [];
  List<double> marks = [];

  double total = 0;
  double converted = 0;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    /// LOAD COs
    var coDoc = await FirebaseFirestore.instance
        .collection("poe_data")
        .doc(widget.subject)
        .collection("CA")
        .doc(selectedCA)
        .get();

    if (coDoc.exists) {
      coList = List<String>.from(coDoc.data()?["values"] ?? []);
    }

    /// LOAD MARKS
    var markDoc = await FirebaseFirestore.instance
        .collection("marks")
        .doc(widget.studentId)
        .collection(widget.subject)
        .doc(selectedCA)
        .get();

    if (markDoc.exists) {
      var data = markDoc.data()!;

      marks = List<double>.from(data["marks"] ?? []);
      total = (data["total"] ?? 0).toDouble();
      converted = (data["converted"] ?? 0).toDouble();
    } else {
      marks = List.generate(coList.length, (_) => 0);
      total = 0;
      converted = 0;
    }

    setState(() {});
  }

  void changeCA(String ca) {
    setState(() {
      selectedCA = ca;
    });
    loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.subject} - Marksheet"),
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
                  onSelected: (_) => changeCA(ca),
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

            /// CO + MARKS (READ ONLY)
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
                                child: Text(
                                    "CO${index + 1}: ${coList[index]}"),
                              ),
                              Container(
                                width: 60,
                                alignment: Alignment.center,
                                child: Text(
                                  index < marks.length
                                      ? marks[index].toString()
                                      : "0",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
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
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total"),
                      Text(total.toStringAsFixed(2)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Converted (out of 20)"),
                      Text(converted.toStringAsFixed(2)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}