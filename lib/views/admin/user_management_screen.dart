import 'package:flutter/material.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/auth_service.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/ModelAuth.dart';
import 'package:online_thesis_management_system_microservices_flutter/utils/token_storage.dart';

class UserManagementScreen extends StatefulWidget {
  @override
  _UserManagementScreenState createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  late Future<List<UserModel>> _usersFuture;
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _usersFuture = _fetchUsers();
  }

  Future<List<UserModel>> _fetchUsers() async {
    String? token = await TokenStorage.getToken();
    if (token == null) {
      throw Exception("Token not found");
    }
    return _authService.getAllUsers(token);
  }

  void _refreshUsers() {
    setState(() {
      _usersFuture = _fetchUsers();
    });
  }

  void _showUserFormDialog({UserModel? user}) {
    final _identityController = TextEditingController(text: user?.identityNumber);
    final _fullNameController = TextEditingController(text: user?.fullName); // New controller
    final _passwordController = TextEditingController();
    String? _selectedRole = user?.role;
    final _formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(user == null ? "Tambah Pengguna Baru" : "Edit Pengguna"),
          content: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _identityController,
                  decoration: InputDecoration(labelText: "Nomor Identitas"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nomor Identitas tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                TextFormField( // New Full Name field
                  controller: _fullNameController,
                  decoration: InputDecoration(labelText: "Nama Lengkap"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nama Lengkap tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                if (user == null) // Password only for new user
                  TextFormField(
                    controller: _passwordController,
                    decoration: InputDecoration(labelText: "Password"),
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Password tidak boleh kosong';
                      }
                      return null;
                    },
                  ),
                DropdownButtonFormField<String>(
                  value: _selectedRole,
                  decoration: InputDecoration(labelText: "Role"),
                  items: ['mahasiswa', 'dosen', 'kaprodi']
                      .map((role) => DropdownMenuItem(value: role, child: Text(role.toUpperCase())))
                      .toList(),
                  onChanged: (value) {
                    _selectedRole = value;
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Role tidak boleh kosong';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  try {
                    String? token = await TokenStorage.getToken();
                    if (token == null) {
                      throw Exception("Token not found");
                    }

                    if (user == null) {
                      await _authService.createUser(
                        token,
                        _identityController.text,
                        _fullNameController.text, // New argument
                        _passwordController.text,
                        _selectedRole!,
                      );
                    } else {
                      await _authService.updateUser(
                        token,
                        user.id, // ID is int now
                        _identityController.text,
                        _fullNameController.text, // New argument
                        _selectedRole!,
                      );
                    }
                    _refreshUsers();
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Pengguna berhasil disimpan!")),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Gagal menyimpan pengguna: $e")),
                    );
                  }
                }
              },
              child: Text("Simpan"),
            ),
          ],
        );
      },
    );
  }

  void _deleteUser(int userId) async { // userId is int now
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Hapus Pengguna"),
          content: Text("Anda yakin ingin menghapus pengguna ini?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  String? token = await TokenStorage.getToken();
                  if (token == null) {
                    throw Exception("Token not found");
                  }
                  await _authService.deleteUser(token, userId);
                  _refreshUsers();
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Pengguna berhasil dihapus!")),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Gagal menghapus pengguna: $e")),
                  );
                }
              },
              child: Text("Hapus"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Manajemen Pengguna"),
      ),
      body: FutureBuilder<List<UserModel>>(
        future: _usersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("Tidak ada pengguna ditemukan."));
          } else {
            final users = snapshot.data!;
            return RefreshIndicator(
              onRefresh: () async {
                _refreshUsers();
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(8.0),
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 4.0),
                    child: ListTile(
                      leading: CircleAvatar(child: Text(user.role[0].toUpperCase())),
                      title: Text("${user.fullName} (${user.identityNumber})"), // Display full name
                      subtitle: Text("Role: ${user.role.toUpperCase()}"), // Display role
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit),
                            onPressed: () => _showUserFormDialog(user: user),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete),
                            onPressed: () => _deleteUser(user.id),
                            color: Colors.red,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showUserFormDialog(),
        child: Icon(Icons.add),
        tooltip: "Tambah Pengguna",
      ),
    );
  }
}
