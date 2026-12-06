import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/api_client.dart';

/// OWNER-only data access for the Admin UI. Never cache passwords or OTPs.
class AdminApi {
  final String token;
  const AdminApi(this.token);

  Future<dynamic> get(String path) async {
    final api = ApiClient();
    try {
      return await api.request('GET', path, token: token);
    } finally {
      api.close();
    }
  }

  Future<List<Map<String, dynamic>>> list(String path) async {
    final result = await get(path);
    if (result is! List) {
      throw const ApiException('Unexpected list from the server.');
    }
    return result
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<Map<String, dynamic>> map(String path) async {
    final result = await get(path);
    if (result is! Map) {
      throw const ApiException('Unexpected data from the server.');
    }
    return Map<String, dynamic>.from(result);
  }

  Future<void> createManager({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final api = ApiClient();
    try {
      await api.request(
        'POST',
        '/owner/managers',
        token: token,
        body: {
          'fullName': name.trim(),
          'email': email.trim().toLowerCase(),
          'phone': phone.trim(),
          'password': password,
        },
      );
    } finally {
      api.close();
    }
  }

  /// Current ApiClient supports GET/POST/PUT only. Use a restricted PATCH.
  Future<void> setManagerStatus(int id, String status) async {
    final client = http.Client();
    try {
      final response = await client
          .patch(
            Uri.parse('${ApiClient.baseUrl}/owner/managers/$id/status'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'status': status}),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        String message = 'Account change failed (HTTP ${response.statusCode}).';
        try {
          final parsed = jsonDecode(response.body);
          if (parsed is Map) {
            final reason =
                parsed['detail'] ?? parsed['message'] ?? parsed['error'];
            if (reason is String && reason.isNotEmpty) message = reason;
          }
        } catch (_) {
          // Keep HTTP error status; never print tokens or response bodies.
        }
        throw ApiException(message);
      }
    } finally {
      client.close();
    }
  }
}
