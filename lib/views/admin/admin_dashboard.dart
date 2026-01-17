import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/auth_service.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/monitoring_service.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/submission_service.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/ModelAuth.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/monitoring_model.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/submission_model.dart';
import 'package:online_thesis_management_system_microservices_flutter/utils/token_storage.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/auth/login_view.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/admin/widgets/admin_profile_card.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/admin/widgets/all_submissions_list.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/admin/widgets/global_stats_grid.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/admin/widgets/system_status_card.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/admin/widgets/user_management_card.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/admin/widgets/reports_analytics_card.dart';

class _DashboardData {
  final UserModel user;
  final GlobalStatsResult stats;
  final List<Submission> submissions;

  _DashboardData({required this.user, required this.stats, required this.submissions});
}

class AdminDashboard extends StatefulWidget {
  @override
  _AdminDashboardState createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  late Future<_DashboardData> _dashboardDataFuture;
  final MonitoringService _monitoringService = MonitoringService();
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
      throw Exception("Token not found");
    }

    final userFuture = _authService.getProfile(token);
    final statsFuture = _monitoringService.getGlobalStats();
    final submissionsFuture = _submissionService.getAllSubmissions(token);

    final results = await Future.wait([userFuture, statsFuture, submissionsFuture]);
    final user = UserModel.fromJson(results[0] as Map<String, dynamic>);
    final stats = results[1] as GlobalStatsResult;
    final submissions = results[2] as List<Submission>;

    return _DashboardData(user: user, stats: stats, submissions: submissions);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Dasbor Admin"),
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
                    // Profile Card
                    AdminProfileCard(
                      name: data.user.fullName,
                      role: data.user.role,
                    ),
                    SizedBox(height: 16),

                    // Global Stats
                    GlobalStatsGrid(stats: data.stats),
                    SizedBox(height: 16),

                    // Quick Actions Grid
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        SizedBox(
                          width: MediaQuery.of(context).size.width / 2 - 24,
                          child: UserManagementCard(),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width / 2 - 24,
                          child: ReportsAnalyticsCard(submissions: data.submissions),
                        ),
                      ],
                    ),
                    
                    SizedBox(height: 16),

                    // All Submissions
                    AllSubmissionsList(submissions: data.submissions),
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
