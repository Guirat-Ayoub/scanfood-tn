import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ai_conversation_model.dart';
import '../models/ai_message_model.dart';
import 'auth_service.dart';

class AIService {
  final AuthService _authService = AuthService();

  Future<Map<String, String>> _headers() async {
    final token = await _authService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('No authenticated session found.');
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> sendMessage({
    required String message,
    int? conversationId,
  }) async {
    final response = await http.post(
      Uri.parse('${AuthService.baseUrl}/ai/chat'),
      headers: await _headers(),
      body: jsonEncode({'conversation_id': conversationId, 'message': message}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final messageData = data['message'] as Map<String, dynamic>;

      return {
        'conversation_id': data['conversation_id'] as int,
        'message': AIMessageModel.fromJson(messageData),
      };
    }

    throw Exception(data['detail'] ?? 'Unable to send your message.');
  }

  Future<List<AIConversationModel>> getConversations() async {
    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/ai/conversations'),
      headers: await _headers(),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return (data as List)
          .map(
            (item) =>
                AIConversationModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    }

    throw Exception(data['detail'] ?? 'Unable to load conversations.');
  }

  Future<List<AIMessageModel>> getConversation(int conversationId) async {
    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/ai/conversations/$conversationId'),
      headers: await _headers(),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final messages = data['messages'] as List;

      return messages
          .map((item) => AIMessageModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    throw Exception(data['detail'] ?? 'Unable to load conversation.');
  }

  Future<void> deleteConversation(int conversationId) async {
    final response = await http.delete(
      Uri.parse('${AuthService.baseUrl}/ai/conversations/$conversationId'),
      headers: await _headers(),
    );

    if (response.statusCode != 204) {
      final data = jsonDecode(response.body);

      throw Exception(data['detail'] ?? 'Unable to delete conversation.');
    }
  }
}
