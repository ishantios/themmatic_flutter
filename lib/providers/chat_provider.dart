import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatApiResponse {
  final bool success;
  final dynamic data;
  final String message;
  final int statusCode;

  ChatApiResponse({
    required this.success,
    required this.data,
    required this.message,
    required this.statusCode,
  });
}

class ChatProvider {
  static const String _baseUrl = 'https://api.tapclub.in';

  Map<String, String> _authHeaders(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  ChatApiResponse _handleResponse(http.Response response) {
    dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      body = {};
    }
    final bool success = body['success'] ??
        (response.statusCode >= 200 && response.statusCode < 300);
    return ChatApiResponse(
      success: success,
      data: body['data'],
      message: body['message'] ?? '',
      statusCode: response.statusCode,
    );
  }

  /// GET /api/v1/messages/conversations
  Future<ChatApiResponse> getConversations(String token) async {
    final uri = Uri.parse('$_baseUrl/api/v1/messages/conversations');
    final response = await http
        .get(uri, headers: _authHeaders(token))
        .timeout(const Duration(seconds: 30));
    return _handleResponse(response);
  }
}