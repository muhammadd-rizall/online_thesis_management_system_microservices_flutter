import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/auth_service.dart';
import 'package:online_thesis_management_system_microservices_flutter/utils/token_storage.dart';

class ReportsAnalyticsScreen extends StatefulWidget {
  const ReportsAnalyticsScreen({Key? key}) : super(key: key);

  @override
  _ReportsAnalyticsScreenState createState() => _ReportsAnalyticsScreenState();
}

class _ReportsAnalyticsScreenState extends State<ReportsAnalyticsScreen> {
  final AuthService _authService = AuthService();
  late Future<List<Map<String, dynamic>>> _topPerformingLecturersFuture;

  @override
  void initState() {
    super.initState();
    _topPerformingLecturersFuture = Future.value([]); // Initialize with empty future
    _fetchReportsData();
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
                title: "Dosen Pembimbing Berkinerja Terbaik",
                future: _topPerformingLecturersFuture,
                builder: (context, data) => _buildTopLecturersList(data),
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

  Widget _buildReportCard<T>({
    required String title,
    required Future<T> future,
    required Widget Function(BuildContext, T) builder,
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
            FutureBuilder<T>(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Text("Error: ${snapshot.error}");
                } else if (snapshot.hasData) {
                  return builder(context, snapshot.data!);
                } else {
                  return Text("No data available.");
                }
              },
            ),
          ],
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
        final lecturerName = lecturerData['lecturer']['full_name'] ?? 'Unknown'; // Use fullName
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
