import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/submission_model.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/dosen/dosen_chat_screen.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/ModelAuth.dart';

class DosenGuidanceScreen extends StatefulWidget {
  final List<Submission> submissions;
  final UserModel currentUser;
  final Future<void> Function() onRefresh;

  const DosenGuidanceScreen({Key? key, required this.submissions, required this.currentUser, required this.onRefresh}) : super(key: key);

  @override
  _DosenGuidanceScreenState createState() => _DosenGuidanceScreenState();
}

class _DosenGuidanceScreenState extends State<DosenGuidanceScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Guidance Sessions"),
      ),
      body: RefreshIndicator(
        onRefresh: widget.onRefresh,
        child: ListView.builder(
          itemCount: widget.submissions.length,
          itemBuilder: (context, index) {
            final submission = widget.submissions[index];
            return ListTile(
              title: Text(submission.title),
              subtitle: Text("Student: ${submission.identityNumber}"),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => DosenChatScreen(
                      submission: submission,
                      currentUser: widget.currentUser,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
