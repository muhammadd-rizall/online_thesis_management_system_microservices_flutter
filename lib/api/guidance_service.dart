import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/guidance_model.dart';

class GuidanceService {
  static const String baseUrl =
      "http://10.0.2.2:8083/api/guidance";

  Map<String, String> _headers(String token) => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

  /// HEALTH CHECK (FIX URL)
  static Future<bool> healthCheck() async {
    try {
      final response =
          await http.get(Uri.parse('http://10.0.2.2:8083/health'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// GET CHAT HISTORY by Submission ID (FIX ENDPOINT)
  Future<List<ChatMessage>> getChatHistory(
      String token, int submissionId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/sessions/$submissionId'),
      headers: _headers(token),
    );

    if (response.statusCode == 200) {
      final responseBody = jsonDecode(response.body);
      final List<dynamic> messagesData = responseBody['data'];
      return messagesData
          .map((e) => ChatMessage.fromJson(e))
          .toList();
    } else {
      throw Exception(
        'Failed to fetch chat history: '
        'Status Code ${response.statusCode}, '
        'Body: ${response.body}',
      );
    }
  }

  /// POST ADD MESSAGE (TIDAK DIUBAH)
  Future<ChatMessage> addMessage({
    required String token,
    required int submissionId,
    required String senderId,
    required String receiverId,
    required String content,
    List<FileAttachment>? attachments,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/sessions'),
      headers: _headers(token),
      body: jsonEncode({
        'submission_id': submissionId,
        'sender_id': senderId,
        'receiver_id': receiverId,
        'message': content,
        'attachments':
            attachments?.map((a) => a.toJson()).toList() ?? [],
      }),
    );

    if (response.statusCode == 201) {
      final responseBody = jsonDecode(response.body);
      return ChatMessage.fromJson(responseBody['data']);
    } else {
      throw Exception(
        'Failed to send message: '
        'Status Code ${response.statusCode}, '
        'Body: ${response.body}',
      );
    }
  }

  /// PATCH VERIFY MESSAGE (TIDAK DIUBAH)
  Future<ChatMessage> verifyMessage({
    required String token,
    required String chatId,
  }) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/verify/$chatId'),
      headers: _headers(token),
    );

    if (response.statusCode == 200) {
      final responseBody = jsonDecode(response.body);
      return ChatMessage.fromJson(responseBody['data']);
    } else {
      throw Exception(
        'Failed to verify message: '
        'Status Code ${response.statusCode}, '
        'Body: ${response.body}',
      );
    }
  }
}
