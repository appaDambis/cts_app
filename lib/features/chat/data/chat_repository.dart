import 'dart:convert';
import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';

/// Repository for the AI chat endpoint.
/// Falls back to a mock response if the backend is unavailable.
class ChatRepository {
  final DioClient _dioClient;

  ChatRepository(this._dioClient);

  /// POST /chat
  Future<String> sendMessage(String message) async {
    try {
      final response = await _dioClient.dio.post(
        ApiConstants.chat,
        data: {'que': message},
      );

      final dynamic rawData = response.data;
      if (rawData == null) {
        return 'No response received.';
      }

      Map<String, dynamic> dataMap;
      if (rawData is Map) {
        dataMap = Map<String, dynamic>.from(rawData);
      } else if (rawData is String) {
        final trimmed = rawData.trim();
        if (trimmed.isEmpty) {
          return 'No response received.';
        }
        try {
          final decoded = jsonDecode(trimmed);
          if (decoded is Map) {
            dataMap = Map<String, dynamic>.from(decoded);
          } else {
            return trimmed;
          }
        } catch (_) {
          if (!trimmed.startsWith('{') && !trimmed.startsWith('[')) {
            return trimmed;
          }
          return 'Error parsing response.';
        }
      } else {
        return 'Invalid response format.';
      }

      final answer = dataMap['ans'] ?? dataMap['response'] ?? dataMap['message'];
      if (answer != null) {
        return answer.toString();
      }

      return 'No response received.';
    } on DioException catch (e) {
      // If backend is not yet available, return a mock response.
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        return _mockResponse(message);
      }
      throw ApiException(
        message: e.response?.data?['que']?.toString() ?? 'Chat request failed',
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// Mock AI responses for development when backend is not ready.
  String _mockResponse(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('password') || lower.contains('reset')) {
      return 'To reset your password, go to Settings → Account → Change Password. '
          'You can also use the "Forgot Password" link on the login screen.';
    }
    if (lower.contains('ticket') || lower.contains('issue')) {
      return 'You can create a new ticket from the Tickets tab. '
          'Tap the + button and fill in the title and description of your issue.';
    }
    if (lower.contains('hello') || lower.contains('hi')) {
      return 'Hello! 👋 I\'m your AI support assistant. '
          'How can I help you today?';
    }
    return 'Thank you for your message. Our AI system is currently being set up. '
        'A support agent will review your request shortly. '
        'In the meantime, you can create a support ticket for faster resolution.';
  }
}
