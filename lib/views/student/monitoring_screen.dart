import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/monitoring_service.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/monitoring_model.dart';

class MonitoringScreen extends StatefulWidget {
  @override
  _MonitoringScreenState createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends State<MonitoringScreen> {
  late Future<GlobalStatsResult> _globalStatsFuture;

  @override
  void initState() {
    super.initState();
    _globalStatsFuture = MonitoringService().getGlobalStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Global Statistics'),
      ),
      body: FutureBuilder<GlobalStatsResult>(
        future: _globalStatsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final stats = snapshot.data!;
            final statItems = [
              {'title': 'Total Submissions', 'value': stats.totalSubmissions, 'icon': Icons.assignment},
              {'title': 'Graduated Submissions', 'value': stats.graduatedSubmissions, 'icon': Icons.school},
              {'title': 'Average Completion Time', 'value': stats.averageCompletionTime, 'icon': Icons.timer},
              {'title': 'Average Progress (%)', 'value': stats.averageProgressPercentage.toStringAsFixed(2) + '%', 'icon': Icons.trending_up},
            ];

            return ListView.separated(
              padding: const EdgeInsets.all(16.0),
              itemCount: statItems.length,
              separatorBuilder: (context, index) => SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = statItems[index];
                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: Icon(item['icon'] as IconData, color: Theme.of(context).primaryColor, size: 32),
                    title: Text(
                      item['title'] as String,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: Text(
                      item['value'].toString(),
                      style: TextStyle(fontSize: 16, color: Colors.black87),
                    ),
                  ),
                );
              },
            );
          } else {
            return Center(child: Text('No data available.'));
          }
        },
      ),
    );
  }
}
