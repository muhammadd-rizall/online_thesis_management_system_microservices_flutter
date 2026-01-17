import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/auth_service.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/admin/admin_dashboard.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/auth/login_view.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/dosen/dosen_dashboard.dart';
import 'package:online_thesis_management_system_microservices_flutter/views/student/student_dashboard.dart';
import 'utils/token_storage.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Thesis Management System',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: AuthCheck(),
    );
  }
}

class AuthCheck extends StatefulWidget {
  @override
  _AuthCheckState createState() => _AuthCheckState();
}

class _AuthCheckState extends State<AuthCheck> {
  late Future<Widget> _initialScreenFuture;

  @override
  void initState() {
    super.initState();
    _initialScreenFuture = _getInitialScreen();
  }

  Future<Widget> _getInitialScreen() async {
    String? token = await TokenStorage.getToken();
    if (token == null) {
      return LoginView();
    }

    try {
      // Validate token and get user profile
      final userProfile = await AuthService().getProfile(token);
      final role = userProfile['role'];

      switch (role.toLowerCase()) {
        case 'mahasiswa':
          return StudentDashboard();
        case 'dosen':
          return DosenDashboard();
        case 'kaprodi':
          return AdminDashboard();
        default:
          // If role is unknown, force login
          return LoginView();
      }
    } catch (e) {
      // If profile fetch fails (e.g., invalid token), force login
      await TokenStorage.clear(); // Clean up invalid token
      return LoginView();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _initialScreenFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        } else if (snapshot.hasError) {
          // In case of error in the future itself, show login
          return LoginView();
        } else if (snapshot.hasData) {
          // When future completes, show the determined screen
          return snapshot.data!;
        } else {
          // Default fallback
          return LoginView();
        }
      },
    );
  }
}