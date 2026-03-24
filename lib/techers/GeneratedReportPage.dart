import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ==================== STUDENT LIST ====================
final List<List<String>> studentsData = [
  ["301","23067571263001","Diya Devdas Jadhav"],
  ["302","23067571263002","Rutuja Manoj Katkar"],
  ["303","23067571263003","Rajiv Gautam Sonkamble"],
  ["304","23067571263004","Shreyasi Shrikant Gujar"],
  ["305","23067571263005","Rushikesh Rajeshkumar Chourasiya"],
  ["306","23067571263006","Sakshi Ramdas Yewale"],
  ["307","23067571263007","Shreyanshu Narendra Raje"],
  ["309","23067571263009","Lotekar Abhishek Jaysing"],
  ["310","23067571263010","Shreya Mangesh Jadhav"],
  ["311","23067571263011","Payal Santosh Pawar"],
  ["312","23067571263012","Shravani Bharat Nalawade"],
  ["313","23067571263013","Shivani Dattatray Wagh"],
  ["314","23067571263014","Hardik Jagannath Kawale"],
  ["315","23067571263015","Pranjala Prasad Kulkarni"],
  ["316","23067571263016","Aman Kiran Jagtap"],
  ["317","23067571263017","Shreya Shamarao Patil"],
  ["318","23067571263018","Shreeyash Lallitkumar Taware"],
  ["319","23067571263019","Nahush Tanaji Thale"],
  ["320","23067571263020","Shubham Abaso Raut"],
  ["321","23067571263021","Karan Bhauso Bide"],
  ["322","23067571263022","Tanuj Arun Sulke"],
  ["323","23067571263023","Aditi Bharat Bhosale"],
  ["324","23067571263024","Devshri Sandip Damle"],
  ["325","23067571263025","Nishant Sunil Ghadage"],
  ["326","23067571263026","Nidhi Jayant Pawar"],
  ["327","23067571263027","Kaveri Balu Aksar"],
  ["328","23067571263028","Kaushal Dhiraj Laddha"],
  ["329","23067571263029","Saurabh Gajanan Todkar"],
  ["330","23067571263030","Pratiksha Pramod Gujale"],
  ["331","23067571263031","Riya Pradeep Kumbhar"],
  ["332","23067571263032","Saurabh Popat Patil"],
  ["333","23067571263033","Darshan Digambar Bhade"],
  ["334","23067571263034","Sumeet Mahendra Pawar"],
  ["335","23067571263035","Shravani Vijay Dhanawade"],
  ["336","23067571263036","Vedant Santosh Pisal"],
  ["337","23067571263037","Asim Javed Sayyed"],
  ["338","23067571263038","Gauri Somnath Kadam"],
  ["339","23067571263039","Uvais Ashpak Hakim"],
  ["340","23067571263040","Digvijay Sunil Salunkhe"],
  ["341","23067571263041","Tanvi Santosh Shelar"],
  ["342","23067571263042","Aryan Vilas Beloshe"],
  ["343","23067571263043","Suhani Pravin Pawar"],
  ["344","23067571263044","Dinesh Baban Jadhav"],
  ["345","23067571263045","Madhura Chandan Yadav"],
  ["346","23067571263046","Prachi Vijay Jadhav"],
  ["347","23067571263047","Amar Balasaheb Mohite"],
  ["348","23067571263048","Raj Shivaji Bhosale"],
  ["349","23067571263049","Trupti Maruti Babar"],
  ["350","23067571263050","Pranav Mahadev Pandole"],
  ["351","23067571263051","Deven Dipak Phule"],
  ["352","23067571263052","Shruti Pramod Chikane"],
  ["353","23067571263053","Siddhesh Dilip Patil"],
  ["354","23067571263054","Payal Dnyaneshwar Babar"],
  ["355","23067571263055","Ganesh Shahaji Kamble"],
  ["356","23067571263056","Abhishek Sudarshan Kadam"],
  ["357","23067571263057","Ayush Lakshman Jadhav"],
  ["358","23067571263058","Bhavesh Ganesh Mahadik"],
  ["359","23067571263059","Mohammad Saad Rafik Sayyed"],
  ["360","23067571263060","Digvijay Dipak Bhise"],
  ["361","23067571263061","Devdatta Pravinkumar Salunkhe"],
  ["362","23067571263062","Sai Umesh Bhise"],
  ["364","23067571263064","Muskan Sameer Makandar"],
  ["365","23067571263065","Siddhi Satish Mane"],
  ["366","23067571263066","Shrawani Vikas Gharge"],
  ["367","23067571263067","Bhakti Bhagwan Borate"],
  ["368","23067571263068","Priya Shankar Lamb"],
  ["369","23067571263069","Atharv Mahesh Jalak"],
];

// ==================== REPORT PAGE ====================
class GeneratedReportPage extends StatefulWidget {
  const GeneratedReportPage({super.key});

  @override
  State<GeneratedReportPage> createState() => _GeneratedReportPageState();
}

class _GeneratedReportPageState extends State<GeneratedReportPage> {

  String selectedSubject = "Deep Learning";
  String selectedCA = "CA1";

  final List<String> subjects = [
    "Deep Learning",
    "Advanced Machine Learning",
    "Development Engineering",
    "Web Development",
    "Cryptography and Network Security",
  ];

  final List<String> caList = ["CA1", "CA2", "CA3"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Generated Report")),

      body: Column(
        children: [

          Padding(
            padding: const EdgeInsets.all(10),
            child: DropdownButtonFormField<String>(
              value: selectedSubject,
              items: subjects.map((sub) {
                return DropdownMenuItem<String>(
                  value: sub,
                  child: Text(sub),
                );
              }).toList(),
              onChanged: (val) {
                setState(() {
                  selectedSubject = val!;
                });
              },
              decoration: const InputDecoration(
                labelText: "Select Subject",
                border: OutlineInputBorder(),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(10),
            child: DropdownButtonFormField<String>(
              value: selectedCA,
              items: caList.map((ca) {
                return DropdownMenuItem<String>(
                  value: ca,
                  child: Text(ca),
                );
              }).toList(),
              onChanged: (val) {
                setState(() {
                  selectedCA = val!;
                });
              },
              decoration: const InputDecoration(
                labelText: "Select CA",
                border: OutlineInputBorder(),
              ),
            ),
          ),

          Expanded(
  child: StreamBuilder<QuerySnapshot>(
    stream: FirebaseFirestore.instance
        .collection("student_pdfs")
        .snapshots(),
    builder: (context, snapshot) {

      // Store submissions by roll number
      Map<String, Map<String, dynamic>> submissions = {};

      if (snapshot.hasData) {
        for (var doc in snapshot.data!.docs) {
          var data = doc.data() as Map<String, dynamic>;

          String dbSubject = (data["subject"] ?? "").toString().trim();
          String dbCA = (data["ca"] ?? "").toString().trim().toUpperCase();
          String rollNo = (data["rollNumber"] ?? "").toString().trim();

          // ✅ STRICT MATCHING
          if (dbSubject == selectedSubject &&
              dbCA == selectedCA.toUpperCase() &&
              rollNo.isNotEmpty) {

            submissions[rollNo] = data;
          }
        }
      }

      return ListView.builder(
        itemCount: studentsData.length + 1,
        itemBuilder: (context, index) {

          if (index == 0) {
            return Container(
              color: Colors.grey.shade300,
              padding: const EdgeInsets.all(10),
              child: const Row(
                children: [
                  Expanded(flex: 2, child: Text("Roll No", style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 4, child: Text("PRN", style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 6, child: Text("Name of Student", style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 2, child: Text("Status", style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
            );
          }

          final student = studentsData[index - 1];

          String rollNo = student[0];
          String prn = student[1];
          String name = student[2];

          String statusText = "Absent";
          Color statusColor = Colors.red;

          if (submissions.containsKey(rollNo)) {
            var doc = submissions[rollNo]!;

            bool isApproved = doc["approved"] == true;

            if (isApproved) {
              statusText = "Submitted"; // ✅ Approved
              statusColor = Colors.green;
            } else {
              statusText = "Pending"; // ✅ Uploaded but not approved
              statusColor = Colors.orange;
            }
          }

          return Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.black12)),
            ),
            child: Row(
              children: [
                Expanded(flex: 2, child: Text(rollNo)),
                Expanded(flex: 4, child: Text(prn)),
                Expanded(flex: 6, child: Text(name)),
                Expanded(
                  flex: 2,
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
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
    );
  }
}