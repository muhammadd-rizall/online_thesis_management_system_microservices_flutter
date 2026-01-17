import 'package:flutter/material.dart';

class DosenStatsCard extends StatelessWidget {
  final int studentsCount;
  final int pendingReviewsCount;
  final int verifiedSessionsCount;

  const DosenStatsCard({
    Key? key,
    required this.studentsCount,
    required this.pendingReviewsCount,
    required this.verifiedSessionsCount,
  }) : super(key: key);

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
          children: [
            // Row pertama: Mhs Bimbingan & Review Pending
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  context,
                  "Mhs. Bimbingan",
                  studentsCount,
                  Icons.people,
                ),
                _buildStatItem(
                  context,
                  "Review Pending",
                  pendingReviewsCount,
                  Icons.pending_actions,
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Row kedua: Sesi Terverifikasi
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildStatItem(
                  context,
                  "Sesi Terverifikasi",
                  verifiedSessionsCount,
                  Icons.check_circle_outline,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
      BuildContext context, String title, int count, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 30, color: Theme.of(context).primaryColor),
        const SizedBox(height: 8),
        Text(
          count.toString(), // pastikan ini > 0
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
