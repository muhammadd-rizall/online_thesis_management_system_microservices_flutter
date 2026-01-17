import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/auth_service.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/submission_model.dart';
import 'package:online_thesis_management_system_microservices_flutter/utils/token_storage.dart';

class ReportsAnalyticsScreen extends StatefulWidget {
  final List<Submission> submissions;

  const ReportsAnalyticsScreen({Key? key, required this.submissions}) : super(key: key);

  @override
  _ReportsAnalyticsScreenState createState() => _ReportsAnalyticsScreenState();
}

class _ReportsAnalyticsScreenState extends State<ReportsAnalyticsScreen> {
  final AuthService _authService = AuthService();
  late Future<List<Map<String, dynamic>>> _topPerformingLecturersFuture;
  late Map<String, int> _submissionStatusDistribution;

  @override
  void initState() {
    super.initState();
    _topPerformingLecturersFuture = Future.value([]); // Initialize with empty future
    _fetchReportsData();
    _submissionStatusDistribution = _calculateStatusDistribution();
  }

  Future<void> _fetchReportsData() async {
    String? token = await TokenStorage.getToken();
    if (token == null) {
      if (mounted) {
        setState(() {
          _topPerformingLecturersFuture = Future.error("Token not found");
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _topPerformingLecturersFuture = _authService.getTopPerformingLecturers(token);
      });
    }
  }

  Map<String, int> _calculateStatusDistribution() {
    final Map<String, int> distribution = {};
    for (var submission in widget.submissions) {
      distribution[submission.status] = (distribution[submission.status] ?? 0) + 1;
    }
    return distribution;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Laporan & Analitik"),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _fetchReportsData();
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildReportCard(
                title: "Distribusi Status Pengajuan",
                child: _buildStatusDistributionChart(),
              ),
              SizedBox(height: 16),
              _buildReportCard(
                title: "Dosen Pembimbing Berkinerja Terbaik",
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _topPerformingLecturersFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Text("Error: ${snapshot.error}");
                    } else if (snapshot.hasData) {
                      return _buildTopLecturersList(snapshot.data!);
                    } else {
                      return Text("No data available.");
                    }
                  },
                ),
              ),
              SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Fitur Export Laporan belum diimplementasikan.")),
                  );
                },
                icon: Icon(Icons.download),
                label: Text("Export Laporan Lengkap"),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  textStyle: TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReportCard({
    required String title,
    required Widget child,
  }) {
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
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildStatusDistributionChart() {
    final List<PieChartSectionData> sections = [];
    _submissionStatusDistribution.forEach((status, count) {
      sections.add(
        PieChartSectionData(
          value: count.toDouble(),
          title: '$status\n($count)',
          radius: 80,
          titleStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      );
    });

    return SizedBox(
      height: 200,
      child: PieChart(
        PieChartData(
          sections: sections,
          sectionsSpace: 2,
          centerSpaceRadius: 40,
        ),
      ),
    );
  }

  Widget _buildTopLecturersList(List<Map<String, dynamic>> data) {
    if (data.isEmpty) {
      return Text("Tidak ada data dosen berkinerja terbaik.");
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: data.map((lecturerData) {
        final lecturerName = lecturerData['lecturer']['full_name'] ?? 'Unknown';
        final performance = lecturerData['performanceMetric'] ?? 'N/A';
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(lecturerName),
              Text("Performance: $performance"),
            ],
          ),
        );
      }).toList(),
    );
  }
}
