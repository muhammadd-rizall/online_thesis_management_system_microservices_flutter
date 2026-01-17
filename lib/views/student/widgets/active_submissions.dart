import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/submission_model.dart';

class ActiveSubmissions extends StatelessWidget {
  final List<Submission> submissions;

  const ActiveSubmissions({
    Key? key,
    required this.submissions,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Filter for active submissions (not 'lulus')
    final activeSubmissions = submissions
        .where((s) => s.status.toLowerCase() != 'lulus')
        .toList();

    if (activeSubmissions.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text("No active submissions."),
        ),
      );
    }

    return Column(
      children: activeSubmissions.map((submission) {
        // Use direct progress from the submission model
        final progressPercentage = submission.totalProgress / 100.0; // Convert to 0.0-1.0 range

        return Card(
          elevation: 2.0,
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  submission.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Status: ${submission.status}"),
                    Text("${submission.completedMilestones}/${submission.totalMilestones} Milestones"),
                  ],
                ),
                SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progressPercentage,
                  backgroundColor: Colors.grey.shade300,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
