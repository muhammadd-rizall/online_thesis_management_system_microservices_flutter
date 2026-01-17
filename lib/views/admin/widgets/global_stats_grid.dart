import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/monitoring_model.dart';

class GlobalStatsGrid extends StatelessWidget {
  final GlobalStatsResult stats;

  const GlobalStatsGrid({Key? key, required this.stats}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Global Statistics", style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: 10),
            GridView.count(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 2.5,
              children: [
                _buildStatItem(context, "Total Submissions", stats.totalSubmissions),
                _buildStatItem(context, "Graduated Submissions", stats.graduatedSubmissions),
                _buildStatItem(context, "Avg. Completion Time", stats.averageCompletionTime),
                _buildStatItem(context, "Avg. Progress (%)", stats.averageProgressPercentage),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String title, dynamic value) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(value.toString(), style: Theme.of(context).textTheme.headlineSmall),
        Text(title, textAlign: TextAlign.center),
      ],
    );
  }
}
