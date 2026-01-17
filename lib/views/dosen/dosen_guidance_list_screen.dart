import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/submission_service.dart'; // Import SubmissionService
import 'package:online_thesis_management_system_microservices_flutter/api/auth_service.dart'; // Import AuthService to get current user ID
import 'package:online_thesis_management_system_microservices_flutter/models/submission_model.dart'; // Import Submission model
import 'package:online_thesis_management_system_microservices_flutter/models/ModelAuth.dart'; // Import UserModel
import 'package:online_thesis_management_system_microservices_flutter/utils/token_storage.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/student/guidance_detail_page.dart'; // This is now GuidanceChatScreen

class DosenGuidanceListScreen extends StatefulWidget {
  final VoidCallback onGuidanceSessionUpdated; // Keep this for dashboard refresh

  const DosenGuidanceListScreen({Key? key, required this.onGuidanceSessionUpdated}) : super(key: key);

  @override
  _DosenGuidanceListScreenState createState() => _DosenGuidanceListScreenState();
}

class _DosenGuidanceListScreenState extends State<DosenGuidanceListScreen> {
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
    // Fetch all submissions that this Dosen is supervising
    // Assuming backend's getAllSubmissions filters by Dosen automatically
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
                      subtitle: Text("Mahasiswa ID: ${submission.identityNumber}\nTicket: ${submission.ticketNumber}"), // Use identityNumber
                      isThreeLine: true,
                      onTap: () {
                        // Navigate to the GuidanceChatScreen for this submission
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => GuidanceChatScreen(
                              submissionId: submission.id,
                              currentUserId: _currentUserId,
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
