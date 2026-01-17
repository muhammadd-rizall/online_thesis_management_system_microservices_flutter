import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/auth_service.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/submission_service.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/ModelAuth.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/submission_model.dart';
import 'package:online_thesis_management_system_microservices_flutter/utils/token_storage.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/auth/login_view.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/dosen/dosen_guidance_screen.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/dosen/widgets/dosen_profile_card.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/dosen/widgets/dosen_stats_card.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/dosen/widgets/pending_reviews_list.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/dosen/widgets/supervised_students_list.dart';

class _DashboardData {
  final UserModel user;
  final int studentsCount; // Mahasiswa bimbingan unik
  final int pendingReviewsCount;
  final int verifiedSessionsCount;
  final List<Submission> submissions;

  _DashboardData({
    required this.user,
    required this.studentsCount,
    required this.pendingReviewsCount,
    required this.verifiedSessionsCount,
    required this.submissions,
  });
}

class DosenDashboard extends StatefulWidget {
  const DosenDashboard({super.key});

  @override
  _DosenDashboardState createState() => _DosenDashboardState();
}

class _DosenDashboardState extends State<DosenDashboard> {
  late Future<_DashboardData> _dashboardDataFuture;
  _DashboardData? _dashboardData; // store fetched data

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

    // Hitung mahasiswa unik berdasarkan identityNumber
    final studentsCount = submissions
        .map((s) => s.identityNumber)  // pakai identityNumber
        .where((id) => id.isNotEmpty)
        .toSet()
        .length;

    // Pending review
    final pendingReviewsCount = submissions
        .where((s) => s.milestones.any(
            (m) => m.status.toLowerCase() == 'pending' || m.status.toLowerCase() == 'progress'))
        .length;

    // Verified sessions
    final verifiedSessionsCount = submissions
        .where((s) => s.milestones.any((m) => m.status.toLowerCase() == 'verified'))
        .length;

    _dashboardData = _DashboardData(
      user: user,
      studentsCount: studentsCount,
      pendingReviewsCount: pendingReviewsCount,
      verifiedSessionsCount: verifiedSessionsCount,
      submissions: submissions,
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

  void _openGuidanceScreen() {
    if (_dashboardData == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => DosenGuidanceScreen(
          submissions: _dashboardData!.submissions,
          currentUser: _dashboardData!.user,
          onRefresh: _refreshData,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Dasbor Dosen"),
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
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Error loading data: ${snapshot.error}"),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _refreshData,
                    child: const Text("Try Again"),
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
                    DosenProfileCard(
                      name: data.user.fullName,
                      nidn: data.user.identityNumber,
                    ),
                    const SizedBox(height: 16),
                    DosenStatsCard(
                      studentsCount: data.studentsCount,
                      pendingReviewsCount: data.pendingReviewsCount,
                      verifiedSessionsCount: data.verifiedSessionsCount,
                    ),
                    const SizedBox(height: 16),
                    Card(
                      elevation: 4.0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: InkWell(
                        onTap: _openGuidanceScreen,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              Icon(Icons.chat, size: 30, color: Theme.of(context).primaryColor),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  "Lihat Bimbingan",
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    PendingReviewsList(
                      submissions: data.submissions,
                      onReviewCompleted: _refreshData,
                    ),
                    const SizedBox(height: 16),
                    SupervisedStudentsList(
                      submissions: data.submissions,
                      allDosenSubmissions: data.submissions,
                    ),
                  ],
                ),
              ),
            );
          } else {
            return const Center(child: Text("No data found."));
          }
        },
      ),
    );
  }
}
