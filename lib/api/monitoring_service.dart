import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/monitoring_model.dart';

class MonitoringService {
  static const String baseUrl = "http://10.0.2.2:8084"; // Reverted to direct port access

  // Removed constructor for baseUrl as it's now static
  // MonitoringService({required this.baseUrl});

  Map<String, String> _headers() => {
        'Content-Type': 'application/json',
      };

  /// HEALTH CHECK
  static Future<bool> healthCheck() async { // Made static again
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/health'),
        // headers: _headers(), // Removed headers for GET request
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// GLOBAL STATS
  Future<GlobalStatsResult> getGlobalStats() async {
    final response = await http.get(
      Uri.parse('$baseUrl/stats/global'),
      // headers: _headers(), // Removed headers for GET request
    );

    if (response.statusCode == 200) {
      // The backend response is not nested under 'data' for this new version
      return GlobalStatsResult.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to fetch global stats: Status Code ${response.statusCode}, Body: ${response.body}');
    }
  }
}
