import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/submission_model.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/dosen/review_milestone_screen.dart'; // To be created

class PendingReviewsList extends StatelessWidget {
  final List<Submission> submissions;
  final VoidCallback onReviewCompleted;

  const PendingReviewsList({
    Key? key,
    required this.submissions,
    required this.onReviewCompleted,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Filter for submissions that have at least one milestone with 'pending' or 'progress' status
    final pendingSubmissions = submissions
        .where((s) => s.milestones.any((m) => m.status.toLowerCase() == 'pending' || m.status.toLowerCase() == 'progress'))
        .toList();

    if (pendingSubmissions.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text("Tidak ada pengajuan yang perlu direview."),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Text(
            "Review Tertunda",
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: pendingSubmissions.length,
          itemBuilder: (context, index) {
            final submission = pendingSubmissions[index];
            return Card(
              margin: EdgeInsets.symmetric(vertical: 4.0),
              child: ListTile(
                title: Text(submission.title),
                subtitle: Text("Mahasiswa: ${submission.identityNumber}"), // Use identityNumber
                trailing: IconButton(
                  icon: Icon(Icons.rate_review),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ReviewMilestoneScreen(
                          submission: submission,
                          onReviewCompleted: onReviewCompleted,
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
