import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/submission_service.dart'; // Import SubmissionService
import 'package:online_thesis_management_system_microservices_flutter/api/auth_service.dart'; // Import AuthService to get current user ID
import 'package:online_thesis_management_system_microservices_flutter/models/submission_model.dart'; // Import Submission model
import 'package:online_thesis_management_system_microservices_flutter/models/ModelAuth.dart'; // Import UserModel
import 'package:online_thesis_management_system_microservices_flutter/utils/token_storage.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/student/guidance_detail_page.dart'; // This will be the ChatScreen

class GuidanceListScreen extends StatefulWidget {
  final VoidCallback onGuidanceSessionUpdated; // Keep this for dashboard refresh

  const GuidanceListScreen({Key? key, required this.onGuidanceSessionUpdated}) : super(key: key);

  @override
  _GuidanceListScreenState createState() => _GuidanceListScreenState();
}

class _GuidanceListScreenState extends State<GuidanceListScreen> {
  late Future<List<Submission>> _submissionsFuture;
  late String _currentUserId; // To store the current logged-in user's ID
  
  final SubmissionService _submissionService = SubmissionService();
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    String? token = await TokenStorage.getToken();
    if (token == null) {
      // Handle token not found, e.g., navigate to login
      return;
    }
    
    // Fetch current user's profile to get their ID
    final userProfile = await _authService.getProfile(token);
    final userModel = UserModel.fromJson(userProfile); // Convert map to UserModel
    _currentUserId = userModel.id.toString(); // Assuming ID is string or convert to string

    setState(() {
      _submissionsFuture = _fetchSubmissions(token);
    });
  }

  Future<List<Submission>> _fetchSubmissions(String token) async {
    // Fetch all submissions for the current student
    // The backend's getAllSubmissions should filter by logged-in student
    return _submissionService.getAllSubmissions(token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Pilih Pengajuan untuk Bimbingan"),
      ),
      body: FutureBuilder<List<Submission>>(
        future: _submissionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("Tidak ada pengajuan ditemukan."));
          } else {
            final submissions = snapshot.data!;
            return RefreshIndicator(
              onRefresh: () async {
                await _initializeData(); // Re-fetch all data including user profile and submissions
                widget.onGuidanceSessionUpdated(); // Notify dashboard to refresh stats
              },
              child: ListView.builder(
                itemCount: submissions.length,
                itemBuilder: (context, index) {
                  final submission = submissions[index];
                  return Card(
                    margin: EdgeInsets.all(8.0),
                    child: ListTile(
                      title: Text(submission.title),
                      subtitle: Text("Ticket: ${submission.ticketNumber}\nStatus: ${submission.status}"),
                      isThreeLine: true,
                      onTap: () {
                        // Navigate to the ChatScreen (GuidanceDetailPage) for this submission
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => GuidanceChatScreen( // Changed from GuidanceDetailPage
                              submissionId: submission.id,
                              currentUserId: _currentUserId,
                              // For receiverId (lecturer), this is still a problem.
                              // Assuming for now, a single fixed lecturer or infer from existing messages.
                              // For MVP, will assume existing chat will define receiver/sender.
                              // For initiating a new chat, we need a way to select a lecturer.
                            ),
                          ),
                        ).then((_) => widget.onGuidanceSessionUpdated()); // Refresh dashboard on return
                      },
                    ),
                  );
                },
              ),
            );
          }
        },
      ),
    );
  }
}
