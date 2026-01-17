import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/submission_model.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/dosen/supervised_student_monitoring_screen.dart';

class SupervisedStudentsList extends StatelessWidget {
  final List<Submission> submissions;
  final List<Submission> allDosenSubmissions; // All submissions for the lecturer

  const SupervisedStudentsList({
    Key? key,
    required this.submissions,
    required this.allDosenSubmissions,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Get unique student IDs from the submissions associated with this lecturer
    final studentIds = submissions.map((s) => s.identityNumber).toSet().toList(); // Changed to identityNumber

    if (studentIds.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text("Tidak ada mahasiswa bimbingan."),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Text(
            "Mahasiswa Bimbingan",
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: studentIds.length,
          itemBuilder: (context, index) {
            final studentId = studentIds[index];
            return Card(
              margin: EdgeInsets.symmetric(vertical: 4.0),
              child: ListTile(
                leading: CircleAvatar(child: Icon(Icons.person)),
                title: Text("Mahasiswa: $studentId"),
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => SupervisedStudentMonitoringScreen(
                        studentId: studentId,
                        allSubmissions: allDosenSubmissions,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}
