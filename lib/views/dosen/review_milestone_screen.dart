import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/submission_service.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/milestone_model.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/submission_model.dart';
import 'package:online_thesis_management_system_microservices_flutter/utils/token_storage.dart';

class ReviewMilestoneScreen extends StatefulWidget {
  final Submission submission;
  final VoidCallback onReviewCompleted;

  const ReviewMilestoneScreen({
    Key? key,
    required this.submission,
    required this.onReviewCompleted,
  }) : super(key: key);

  @override
  _ReviewMilestoneScreenState createState() => _ReviewMilestoneScreenState();
}

class _ReviewMilestoneScreenState extends State<ReviewMilestoneScreen> {
  final SubmissionService _submissionService = SubmissionService();
  bool _isLoading = false;

  Future<void> _updateMilestoneStatus(Milestone milestone, String status) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final token = await TokenStorage.getToken();
      if (token == null) {
        throw Exception("Token not found");
      }

      await _submissionService.reviewMilestone(
        token: token,
        milestoneId: milestone.id,
        status: status,
      );

      widget.onReviewCompleted();
      Navigator.of(context).pop();

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to review milestone: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Review Milestones"),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Title: ${widget.submission.title}", style: Theme.of(context).textTheme.headlineLarge),
                  SizedBox(height: 8),
                  Text("Student: ${widget.submission.identityNumber}"), // Corrected
                  SizedBox(height: 16),
                  ...widget.submission.milestones.map((milestone) {
                    return Card(
                      margin: EdgeInsets.symmetric(vertical: 8.0),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(milestone.milestoneName, style: Theme.of(context).textTheme.titleLarge), // Corrected
                            SizedBox(height: 8),
                            Text("Content: ${milestone.content}"),
                            SizedBox(height: 8),
                            Text("Status: ${milestone.status}"),
                            SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                ElevatedButton(
                                  onPressed: () => _updateMilestoneStatus(milestone, 'approved'),
                                  child: Text("Approve"),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                ),
                                SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () => _updateMilestoneStatus(milestone, 'rejected'),
                                  child: Text("Reject"),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
    );
  }
}