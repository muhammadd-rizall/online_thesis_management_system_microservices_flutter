import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/admin/reports_analytics_screen.dart'; // To be created

class ReportsAnalyticsCard extends StatelessWidget {
  const ReportsAnalyticsCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => ReportsAnalyticsScreen()),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Laporan & Analitik",
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.analytics, size: 30, color: Theme.of(context).primaryColor),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Lihat berbagai laporan dan analisis sistem.",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  Icon(Icons.chevron_right),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
