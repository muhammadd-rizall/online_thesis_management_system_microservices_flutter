import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ModelAuth.dart'; // Import UserModel
import '../models/auth_response.dart';
import '../utils/token_storage.dart';

class AuthService {
  static const String baseUrl =
      "http://10.0.2.2:8081/api/auth"; // Corrected to include /api/auth
  // Web/Desktop → http://localhost:8081/api/auth

  Map<String, String> _headers(String? token) {
    final Map<String, String> header = {"Content-Type": "application/json"};
    if (token != null) {
      header["Authorization"] = "Bearer $token";
    }
    return header;
  }

  /// HEALTH CHECK
  static Future<bool> healthCheck() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/health'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// REGISTER
  Future<AuthResponse?> register({
    required String identityNumber,
    required String fullName, // New field
    required String password,
    required String role,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: _headers(null),
      body: jsonEncode({
        "identity_number": identityNumber,
        "full_name": fullName, // New field
        "password": password,
        "role": role,
      }),
    );

    if (response.statusCode == 201) {
      final responseBody = jsonDecode(response.body);
      // Backend returns {"success": true, "message": "...", "data": AuthResponse}
      final authResponse = AuthResponse.fromJson(responseBody['data']);
      await TokenStorage.saveToken(authResponse.token);
      return authResponse;
    }
    throw Exception(
      'Failed to register: Status Code ${response.statusCode}, Body: ${response.body}',
    );
  }

  /// LOGIN
  Future<AuthResponse?> login({
    required String identityNumber,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: _headers(null),
      body: jsonEncode({
        "identity_number": identityNumber,
        "password": password,
      }),
    );

    if (response.statusCode == 200) {
      final responseBody = jsonDecode(response.body);
      // Backend returns {"success": true, "message": "...", "data": AuthResponse}
      final authResponse = AuthResponse.fromJson(responseBody['data']);
      await TokenStorage.saveToken(authResponse.token);
      return authResponse;
    }
    throw Exception(
      'Failed to login: Status Code ${response.statusCode}, Body: ${response.body}',
    );
  }

  Future<Map<String, dynamic>> getProfile(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/profile'),
      headers: _headers(token), // Send token in Authorization header
    );

    if (response.statusCode == 200) {
      final responseBody = jsonDecode(response.body);
      // Backend's GetProfile returns {"success": true, "data": UserInfo}
      return responseBody['data'];
    } else {
      throw Exception(
        'Failed to load profile: Status Code ${response.statusCode}, Body: ${response.body}',
      );
    }
  }

  Future<List<UserModel>> getAllUsers(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/users'),
      headers: _headers(token),
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      // Kalau backend pakai wrapper { success, data }
      final List<dynamic> data = decoded is Map<String, dynamic>
          ? decoded['data']
          : decoded;

      return data.map((e) => UserModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load users: ${response.body}');
    }
  }

  Future<UserModel> createUser(
    String token,
    String identityNumber,
    String fullName,
    String password,
    String role,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users'),
      headers: _headers(token),
      body: jsonEncode({
        "identity_number": identityNumber,
        "full_name": fullName, // New field
        "password": password,
        "role": role,
      }),
    );

    if (response.statusCode == 201) {
      final responseBody = jsonDecode(response.body);
      return UserModel.fromJson(responseBody['data']);
    } else {
      throw Exception('Failed to create user');
    }
  }

  Future<UserModel> updateUser(
    String token,
    int userId,
    String identityNumber,
    String fullName,
    String role,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/users/$userId'),
      headers: _headers(token),
      body: jsonEncode({
        "identity_number": identityNumber,
        "full_name": fullName, // New field
        "role": role,
      }),
    );

    if (response.statusCode == 200) {
      final responseBody = jsonDecode(response.body);
      return UserModel.fromJson(responseBody['data']);
    } else {
      throw Exception('Failed to update user');
    }
  }

  Future<void> deleteUser(String token, int userId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/users/$userId'),
      headers: _headers(token),
    );

    if (response.statusCode != 204) {
      // 204 No Content for successful deletion
      throw Exception('Failed to delete user');
    }
  }

  Future<List<Map<String, dynamic>>> getTopPerformingLecturers(
    String token,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl/lecturers/top'),
      headers: _headers(token),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => e as Map<String, dynamic>).toList();
    } else {
      throw Exception('Failed to fetch top performing lecturers');
    }
  }
}
