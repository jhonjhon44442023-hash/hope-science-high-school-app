import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const HopeApp());
}

const blue = Color(0xFF1769AA);
const lightBlue = Color(0xFFEAF4FF);

class HopeApp extends StatelessWidget {
  const HopeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HOPE Science High School',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        scaffoldBackgroundColor: lightBlue,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class Student {
  String name;
  String father;
  String phone;
  String address;
  String className;
  String section;
  double fee;
  bool paid;
  String attendance;

  Student({
    required this.name,
    required this.father,
    required this.phone,
    required this.address,
    required this.className,
    required this.section,
    required this.fee,
    this.paid = false,
    this.attendance = 'Not Marked',
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'father': father,
    'phone': phone,
    'address': address,
    'className': className,
    'section': section,
    'fee': fee,
    'paid': paid,
    'attendance': attendance,
  };

  factory Student.fromJson(Map<String, dynamic> j) => Student(
    name: j['name'],
    father: j['father'],
    phone: j['phone'],
    address: j['address'],
    className: j['className'],
    section: j['section'],
    fee: (j['fee'] as num).toDouble(),
    paid: j['paid'] ?? false,
    attendance: j['attendance'] ?? 'Not Marked',
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Student> students = [];

  @override
  void initState() {
    super.initState();
    loadStudents();
  }

  Future<void> loadStudents() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('students');
    if (data != null) {
      setState(() {
        students = (jsonDecode(data) as List)
            .map((e) => Student.fromJson(e))
            .toList();
      });
    }
  }

  Future<void> saveStudents() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'students',
      jsonEncode(students.map((e) => e.toJson()).toList()),
    );
  }

  void addStudent() async {
    final student = await Navigator.push<Student>(
      context,
      MaterialPageRoute(builder: (_) => const AddStudentPage()),
    );

    if (student != null) {
      setState(() => students.add(student));
      await saveStudents();
    }
  }

  void openPage(String title) {
    if (title == 'Add Student') {
      addStudent();
    } else if (title == 'Students') {
      Navigator.push(context,
        MaterialPageRoute(
          builder: (_) => StudentsPage(
            students: students,
            onUpdate: saveStudents,
          ),
        ),
      ).then((_) => setState(() {}));
    } else {
      Navigator.push(context,
        MaterialPageRoute(
          builder: (_) => FeaturePage(
            title: title,
            students: students,
            onUpdate: () async {
              await saveStudents();
              setState(() {});
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = [
      ['Add Student', Icons.person_add],
      ['Students', Icons.people],
      ['Attendance', Icons.calendar_month],
      ['Fees Management', Icons.account_balance_wallet],
      ['Teacher Attendance', Icons.access_time],
      ['Teachers', Icons.groups],
      ['Timetable', Icons.schedule],
      ['Homework', Icons.menu_book],
      ['Exams & Results', Icons.school],
      ['Notices', Icons.notifications],
      ['Reports', Icons.bar_chart],
      ['Library', Icons.local_library],
      ['Parents Portal', Icons.family_restroom],
      ['Expenses', Icons.receipt_long],
      ['Certificates', Icons.workspace_premium],
      ['Backup & Restore', Icons.cloud_sync],
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('HOPE Science High School'),
        backgroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF123A70), blue],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              children: [
                Icon(Icons.menu_book, color: Colors.white, size: 55),
                Text('HOPE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 35,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text('SCIENCE HIGH SCHOOL',
                  style: TextStyle(
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'TOTAL STUDENTS: ${students.length}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: blue,
            ),
          ),
          const SizedBox(height: 15),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: options.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.15,
            ),
            itemBuilder: (context, index) {
              final item = options[index];
              return InkWell(
                onTap: () => openPage(item[0] as String),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(item[1] as IconData,
                          size: 38, color: blue),
                      const SizedBox(height: 10),
                      Text(
                        item[0] as String,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: blue,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class AddStudentPage extends StatefulWidget {
  const AddStudentPage({super.key});

  @override
  State<AddStudentPage> createState() => _AddStudentPageState();
}

class _AddStudentPageState extends State<AddStudentPage> {
  final name = TextEditingController();
  final father = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  final section = TextEditingController();
  final fee = TextEditingController();

  String className = 'Class 1';

  final classes = [
    'Play Group', 'Nursery', 'Prep',
    'Class 1', 'Class 2', 'Class 3',
    'Class 4', 'Class 5', 'Class 6',
    'Class 7', 'Class 8', 'Class 9',
    'Class 10', '1st Year', '2nd Year'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Student')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const CircleAvatar(
            radius: 45,
            backgroundColor: Colors.white,
            child: Icon(Icons.person, size: 50, color: blue),
          ),
          const SizedBox(height: 20),
          field(name, 'Student Name'),
          field(father, 'Father Name'),
          field(phone, 'Mobile Number'),
          field(address, 'Home Address'),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: className,
            decoration: const InputDecoration(
              labelText: 'Select Class',
            ),
            items: classes.map((c) =>
              DropdownMenuItem(value: c, child: Text(c))
            ).toList(),
            onChanged: (v) => setState(() => className = v!),
          ),
          const SizedBox(height: 12),
          field(section, 'Section'),
          field(fee, 'Monthly Fee (PKR)',
              type: TextInputType.number),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () {
              if (name.text.trim().isEmpty ||
                  father.text.trim().isEmpty ||
                  fee.text.trim().isEmpty ||
                  double.tryParse(fee.text) == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter required information'),
                  ),
                );
                return;
              }

              Navigator.pop(
                context,
                Student(
                  name: name.text.trim(),
                  father: father.text.trim(),
                  phone: phone.text.trim(),
                  address: address.text.trim(),
                  className: className,
                  section: section.text.trim(),
                  fee: double.parse(fee.text),
                ),
              );
            },
            child: const Padding(
              padding: EdgeInsets.all(15),
              child: Text('SAVE STUDENT'),
            ),
          ),
        ],
      ),
    );
  }

  Widget field(TextEditingController controller, String label,
      {TextInputType type = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}

class StudentsPage extends StatefulWidget {
  final List<Student> students;
  final Future<void> Function() onUpdate;

  const StudentsPage({
    super.key,
    required this.students,
    required this.onUpdate,
  });

  @override
  State<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends State<StudentsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Students List')),
      body: ListView.builder(
        itemCount: widget.students.length,
        itemBuilder: (context, index) {
          final s = widget.students[index];
          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.person),
              ),
              title: Text(s.name),
              subtitle: Text(
                '${s.className} - ${s.section}\nFather: ${s.father}',
              ),
              isThreeLine: true,
              trailing: Text('Rs ${s.fee.toStringAsFixed(0)}'),
            ),
          );
        },
      ),
    );
  }
}

class FeaturePage extends StatefulWidget {
  final String title;
  final List<Student> students;
  final Future<void> Function() onUpdate;

  const FeaturePage({
    super.key,
    required this.title,
    required this.students,
    required this.onUpdate,
  });

  @override
  State<FeaturePage> createState() => _FeaturePageState();
}

class _FeaturePageState extends State<FeaturePage> {
  @override
  Widget build(BuildContext context) {
    final isAttendance = widget.title == 'Attendance';
    final isFees = widget.title == 'Fees Management';

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: widget.students.isEmpty
          ? const Center(child: Text('Please add students first'))
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                if (isAttendance || isFees)
                  ...widget.students.map((s) => Card(
                    child: ListTile(
                      title: Text(s.name),
                      subtitle: Text(
                        '${s.className} - ${s.section}',
                      ),
                      trailing: isAttendance
                          ? DropdownButton<String>(
                              value: s.attendance,
                              items: [
                                'Not Marked',
                                'Present',
                                'Absent',
                                'Leave',
                              ].map((v) => DropdownMenuItem(
                                value: v,
                                child: Text(v),
                              )).toList(),
                              onChanged: (v) async {
                                setState(() => s.attendance = v!);
                                await widget.onUpdate();
                              },
                            )
                          : TextButton(
                              onPressed: () async {
                                setState(() => s.paid = !s.paid);
                                await widget.onUpdate();
                              },
                              child: Text(s.paid ? 'PAID' : 'UNPAID'),
                            ),
                    ),
                  )),
                if (!isAttendance && !isFees)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'This module will be developed in the next stage.',
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
    );
  }
}
