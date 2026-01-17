import 'package:flutter/material.dart';
// import 'package:online_thesis_management_system_microservices_flutter/api/monitoring_service.dart'; // Removed
// import 'package:online_thesis_management_system_microservices_flutter/models/monitoring_model.dart'; // Removed
import 'package:online_thesis_management_system_microservices_flutter/models/submission_model.dart';
// import 'package:online_thesis_management_system_microservices_flutter/views/student/widgets/active_submissions.dart'; // Not needed
// import 'package:online_thesis_management_system_microservices_flutter/views/student/widgets/risk_score_alert.dart'; // Not needed

class SupervisedStudentMonitoringScreen extends StatefulWidget {
  final String studentId;
  final List<Submission> allSubmissions; // All submissions from the lecturer

  const SupervisedStudentMonitoringScreen({
    Key? key,
    required this.studentId,
    required this.allSubmissions,
  }) : super(key: key);

  @override
  _SupervisedStudentMonitoringScreenState createState() =>
      _SupervisedStudentMonitoringScreenState();
}

class _SupervisedStudentMonitoringScreenState
    extends State<SupervisedStudentMonitoringScreen> {
  late List<Submission> _studentSubmissions;
  // final MonitoringService _monitoringService = // Removed
  //     MonitoringService(baseUrl: "http://10.0.2.2/api/monitoring"); // Removed

  @override
  void initState() {
    super.initState();
    _studentSubmissions = widget.allSubmissions
        .where((s) => s.identityNumber == widget.studentId) // Changed from studentId to identityNumber
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Monitoring Mahasiswa"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Detail untuk Mahasiswa: ${widget.studentId}",
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: 16),
            if (_studentSubmissions.isEmpty)
              Text("Mahasiswa ini belum memiliki pengajuan."),
            ..._studentSubmissions.map((submission) {
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        submission.title,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),
                      // Removed RiskScoreAlert usage
                      SizedBox.shrink(),
                      SizedBox(height: 8),
                      _buildMilestoneProgress(submission),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildMilestoneProgress(Submission submission) {
    // Use direct progress from the submission model
    final progressPercentage = submission.totalProgress / 100.0; // Convert to 0.0-1.0 range

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Progress: ${submission.completedMilestones}/${submission.totalMilestones} Milestones",
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SizedBox(height: 8),
        LinearProgressIndicator(
          value: progressPercentage,
          minHeight: 10,
          backgroundColor: Colors.grey.shade300,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
        ),
      ],
    );
  }
}
