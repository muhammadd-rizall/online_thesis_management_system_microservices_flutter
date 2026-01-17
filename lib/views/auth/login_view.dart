import 'package:flutter/material.dart';
import '../../api/auth_service.dart';
import '../../models/auth_response.dart';
import '../../utils/token_storage.dart';
import '../dosen/dosen_dashboard.dart';
import '../student/student_dashboard.dart';
import '../admin/admin_dashboard.dart';

class LoginView extends StatefulWidget {
  @override
  _LoginViewState createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _identityController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  String? _errorMessage;

  void _login() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      try {
        AuthResponse? authResponse = await _authService.login(
          identityNumber: _identityController.text,
          password: _passwordController.text,
        );

        if (authResponse != null) {
          _navigateToDashboard(authResponse.user.role);
        } else {
          setState(() {
            _errorMessage = "Login Gagal. Periksa kembali nomor identitas dan password.";
          });
        }
      } catch (e) {
        setState(() {
          _errorMessage = "Terjadi kesalahan: $e";
        });
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _navigateToDashboard(String role) {
    Widget dashboard;
    switch (role.toLowerCase()) {
      case 'mahasiswa':
        dashboard = StudentDashboard();
        break;
      case 'dosen':
        dashboard = DosenDashboard();
        break;
      case 'kaprodi':
        dashboard = AdminDashboard();
        break;
      default:
        setState(() {
          _errorMessage = "Peran tidak dikenali: $role";
        });
        return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => dashboard),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.school, size: 80, color: Theme.of(context).primaryColor),
              SizedBox(height: 20),
              Text(
                "Selamat Datang",
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(
                "Sistem Manajemen Skripsi Online",
                style: Theme.of(context).textTheme.bodySmall,
              ),
              SizedBox(height: 40),
              Card(
                elevation: 8.0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _identityController,
                          decoration: InputDecoration(
                            labelText: "Nomor Identitas (NIM/NIP)",
                            prefixIcon: Icon(Icons.person),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Nomor Identitas tidak boleh kosong';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          decoration: InputDecoration(
                            labelText: "Password",
                            prefixIcon: Icon(Icons.lock),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          obscureText: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Password tidak boleh kosong';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 24),
                        _isLoading
                            ? CircularProgressIndicator()
                            : SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _login,
                                  child: Text("Login"),
                                  style: ElevatedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                        if (_errorMessage != null) ...[
                          SizedBox(height: 16),
                          Text(
                            _errorMessage!,
                            style: TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                        ]
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
