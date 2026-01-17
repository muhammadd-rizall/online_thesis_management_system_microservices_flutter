import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/auth_service.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/submission_service.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/guidance_service.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/monitoring_service.dart';

class SystemStatusCard extends StatefulWidget {
  const SystemStatusCard({Key? key}) : super(key: key);

  @override
  _SystemStatusCardState createState() => _SystemStatusCardState();
}

class _SystemStatusCardState extends State<SystemStatusCard> {
  late Future<Map<String, bool>> _systemStatusFuture;

  final GuidanceService _guidanceService =
      GuidanceService(); // Initialized without baseUrl
  final MonitoringService _monitoringService =
      MonitoringService(); // Initialized without baseUrl

  @override
  void initState() {
    super.initState();
    _systemStatusFuture = _fetchSystemStatus();
  }

  Future<Map<String, bool>> _fetchSystemStatus() async {
    final Map<String, bool> status = {};
    
    // Auth Service
    status['Auth Service'] = await AuthService.healthCheck();
    // Submission Service
    status['Submission Service'] = await SubmissionService.healthCheck();
    // Guidance Service
    status['Guidance Service'] = await GuidanceService.healthCheck(); // Called statically
    // Monitoring Service
    status['Monitoring Service'] = await MonitoringService.healthCheck(); // Called statically

    return status;
  }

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
              "Status Sistem",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 16),
            FutureBuilder<Map<String, bool>>(
              future: _systemStatusFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Text("Error loading system status: ${snapshot.error}");
                } else if (snapshot.hasData) {
                  final status = snapshot.data!;
                  return Column(
                    children: status.entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(entry.key),
                            Icon(
                              entry.value ? Icons.check_circle : Icons.cancel,
                              color: entry.value ? Colors.green : Colors.red,
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                } else {
                  return Text("No system status data.");
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
