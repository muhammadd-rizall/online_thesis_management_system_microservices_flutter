import 'package:flutter/material.dart';

class StatsCard extends StatelessWidget {
  final int submissionsCount;
  final int completedMilestonesCount;

  const StatsCard({
    Key? key,
    required this.submissionsCount,
    required this.completedMilestonesCount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem(context, "Pengajuan", submissionsCount, Icons.description),
            _buildStatItem(context, "Milestone Selesai", completedMilestonesCount, Icons.check_circle),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String title, int count, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 32, color: Theme.of(context).colorScheme.secondary),
        SizedBox(height: 8),
        Text(
          count.toString(),
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 4),
        Text(
          title,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
