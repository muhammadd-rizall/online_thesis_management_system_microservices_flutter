import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/submission_model.dart';

class AllSubmissionsList extends StatelessWidget {
  final List<Submission> submissions;

  const AllSubmissionsList({Key? key, required this.submissions}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "All Submissions (${submissions.length})",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: submissions.length,
              itemBuilder: (context, index) {
                final submission = submissions[index];
                return ListTile(
                  title: Text(submission.title),
                  subtitle: Text("Student: ${submission.identityNumber} | Status: ${submission.status}"),
                  onTap: () {
                    // TODO: Navigate to a detailed submission view
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
