import 'package:flutter/material.dart';

class QuickActions extends StatelessWidget {
  final VoidCallback onCreateSubmission;
  final VoidCallback onChatWithLecturer;
  final VoidCallback onMonitorRiskScore;

  const QuickActions({
    Key? key,
    required this.onCreateSubmission,
    required this.onChatWithLecturer,
    required this.onMonitorRiskScore,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 24, // Increased spacing
      mainAxisSpacing: 24, // Increased spacing
      children: [
        _buildActionCard(
          context,
          icon: Icons.add_to_photos,
          label: "Buat Pengajuan",
          onTap: onCreateSubmission,
        ),
        _buildActionCard(
          context,
          icon: Icons.chat_bubble_outline,
          label: "Chat Dosen",
          onTap: onChatWithLecturer,
        ),
        _buildActionCard(
          context,
          icon: Icons.bar_chart,
          label: "Statistik Global",
          onTap: onMonitorRiskScore,
        ),
      ],
    );
  }

  Widget _buildActionCard(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap}) {
    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Theme.of(context).primaryColor),
            SizedBox(height: 12), // Increased spacing
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
