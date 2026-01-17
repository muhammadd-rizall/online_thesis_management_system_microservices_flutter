import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/submission_model.dart'; // Ensure Milestone model is correctly imported from here as well

class SubmissionService {
  static const String baseUrl = "http://10.0.2.2:8082/api/academic"; // Corrected to include /api/academic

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
      final response = await http.get(Uri.parse('$baseUrl/health')); // Adjusted health check URL
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// GET ALL SUBMISSIONS (for authenticated user)
  Future<List<Submission>> getAllSubmissions(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/submissions'),
      headers: _headers(token),
    );

    if (response.statusCode == 200) {
      final responseBody = jsonDecode(response.body);
      // Backend returns {"success": true, "data": submissionsArray}
      final List<dynamic> data = responseBody['data'];
      return data.map((e) => Submission.fromJson(e)).toList();
    } else {
      throw Exception("Failed to fetch submissions: Status Code ${response.statusCode}, Body: ${response.body}");
    }
  }

  /// CREATE SUBMISSION
  Future<Map<String, dynamic>> createSubmission(String token, String title, String? abstractContent) async {
    final response = await http.post(
      Uri.parse('$baseUrl/submissions'),
      headers: _headers(token),
      body: jsonEncode({
        "title": title,
        "abstract": abstractContent,
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) { // Accept 200 and 201
      final responseBody = jsonDecode(response.body);
      // Backend returns {"success": true, "message": "...", "data": {"id": ..., "ticket_number": ...}}
      if (responseBody['data'] != null) {
        return responseBody['data'];
      }
      // If 'data' is null, but success is true, return an empty map or handle as needed
      if (responseBody['success'] == true) {
        return {}; // Or throw a more specific error about missing data
      }
    }
    throw Exception("Failed to create submission: Status Code ${response.statusCode}, Body: ${response.body}");
  }

  Future<void> updateMilestoneContent(
    String token,
    int milestoneId,
    String content,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/milestones/$milestoneId'),
      headers: _headers(token),
      body: jsonEncode({
        "content": content,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Gagal update milestone: Status ${response.statusCode}, Body: ${response.body}");
    }
  }

  /// DOSEN: REVIEW MILESTONE (updates status and adds notes)
  Future<void> reviewMilestone({
    required String token,
    required int milestoneId,
    required String status,
    String? notes,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/milestones/$milestoneId'),
      headers: _headers(token),
      body: jsonEncode({
        "status": status,
        "notes": notes,
      }),
    );

    if (response.statusCode == 200) {
      final responseBody = jsonDecode(response.body);
      if (!(responseBody['success'] ?? false)) {
        throw Exception("Backend reported failure: ${responseBody['message']}");
      }
    } else {
      throw Exception("Failed to review milestone: Status Code ${response.statusCode}, Body: ${response.body}");
    }
  }

  // TODO: The new backend does NOT have specific APIs for approving/rejecting entire submissions.
  // This functionality is broken until such APIs are added.
  /*
  Future<void> approveSubmission(String token, String ticketNumber) async {
    final response = await http.put(
      Uri.parse('$baseUrl/submissions/$ticketNumber/approve'),
      headers: _headers(token),
    );

    if (response.statusCode != 200) {
      throw Exception("Gagal menyetujui pengajuan");
    }
  }

  Future<void> rejectSubmission(String token, String ticketNumber) async {
    final response = await http.put(
      Uri.parse('$baseUrl/submissions/$ticketNumber/reject'),
      headers: _headers(token),
    );

    if (response.statusCode != 200) {
      throw Exception("Gagal menolak pengajuan");
    }
  }
  */
}
