import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/auth_service.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/submission_service.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/ModelAuth.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/submission_model.dart';
import 'package:online_thesis_management_system_microservices_flutter/utils/token_storage.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/auth/login_view.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/student/widgets/active_submissions.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/student/widgets/profile_card.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/student/widgets/quick_actions.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/student/widgets/stats_card.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/student/monitoring_screen.dart';

// Import new screens for quick actions
import 'package:online_thesis_management_system_microservices_flutter/views/student/submission_form_screen.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/student/guidance_list_screen.dart';

class _DashboardData {
  final UserModel user;
  final int submissionsCount;
  final int completedMilestonesCount;
  final List<Submission> submissions;

  _DashboardData({
    required this.user,
    required this.submissionsCount,
    required this.completedMilestonesCount,
    required this.submissions,
  });
}

class StudentDashboard extends StatefulWidget {
  @override
  _StudentDashboardState createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  late Future<_DashboardData> _dashboardDataFuture;
  _DashboardData? _dashboardData; // Store the fetched data here

  final AuthService _authService = AuthService();
  final SubmissionService _submissionService = SubmissionService();

  @override
  void initState() {
    super.initState();
    _dashboardDataFuture = _fetchDashboardData();
  }

  Future<_DashboardData> _fetchDashboardData() async {
    String? token = await TokenStorage.getToken();
    if (token == null) {
      _navigateToLogin();
      throw Exception('Token not found');
    }

    final user = UserModel.fromJson(await _authService.getProfile(token));
    final submissions = await _submissionService.getAllSubmissions(token);

    int completedMilestonesCount = 0;
    for (var submission in submissions) {
      completedMilestonesCount += submission.completedMilestones;
    }

    // Store the fetched data
    _dashboardData = _DashboardData(
      user: user,
      submissions: submissions,
      submissionsCount: submissions.length,
      completedMilestonesCount: completedMilestonesCount,
    );
    return _dashboardData!;
  }

  Future<void> _refreshData() async {
    setState(() {
      _dashboardDataFuture = _fetchDashboardData();
    });
  }

  void _logout() async {
    await TokenStorage.clear();
    _navigateToLogin();
  }

  void _navigateToLogin() {
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => LoginView()),
        (Route<dynamic> route) => false,
      );
    }
  }

  void _onCreateSubmission() {
    // Check if data is loaded before navigating
    if (_dashboardData == null) return; 

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SubmissionFormScreen(
          onSubmissionSuccess: _refreshData,
        ),
      ),
    );
  }

  void _onChatWithLecturer() {
    // Check if data is loaded before navigating
    if (_dashboardData == null) return; 

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => GuidanceListScreen(
          onGuidanceSessionUpdated: _refreshData,
        ),
      ),
    );
  }

  void _onMonitorStats() {
    if (_dashboardData == null) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => MonitoringScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Dasbor Mahasiswa"),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: _logout,
            tooltip: "Logout",
          ),
        ],
      ),
      body: FutureBuilder<_DashboardData>(
        future: _dashboardDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Error loading data: ${snapshot.error}"),
                  SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _refreshData,
                    child: Text("Try Again"),
                  )
                ],
              ),
            );
          } else if (snapshot.hasData) {
            final data = snapshot.data!;
            return RefreshIndicator(
              onRefresh: _refreshData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ProfileCard(
                      name: data.user.fullName, // Use fullName
                      nim: data.user.identityNumber,
                    ),
                    SizedBox(height: 16),
                    StatsCard(
                      submissionsCount: data.submissionsCount,
                      completedMilestonesCount: data.completedMilestonesCount,
                    ),
                    SizedBox(height: 24),
                    Text(
                      "Tindakan Cepat",
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    SizedBox(height: 8),
                    QuickActions(
                      onCreateSubmission: _dashboardData != null ? _onCreateSubmission : () {},
                      onChatWithLecturer: _dashboardData != null ? _onChatWithLecturer : () {},
                      onMonitorRiskScore: _dashboardData != null ? _onMonitorStats : () {},
                    ),
                    SizedBox(height: 24),
                    Text(
                      "Pengajuan Aktif",
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    SizedBox(height: 8),
                    ActiveSubmissions(submissions: data.submissions),
                  ],
                ),
              ),
            );
          } else {
            return Center(child: Text("No data found."));
          }
        },
      ),
    );
  }
}

