import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/admin/user_management_screen.dart'; // To be created

class UserManagementCard extends StatelessWidget {
  const UserManagementCard({Key? key}) : super(key: key);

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
            MaterialPageRoute(builder: (context) => UserManagementScreen()),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Manajemen Pengguna",
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.people, size: 30, color: Theme.of(context).primaryColor),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Kelola pengguna mahasiswa, dosen, dan kaprodi.",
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
