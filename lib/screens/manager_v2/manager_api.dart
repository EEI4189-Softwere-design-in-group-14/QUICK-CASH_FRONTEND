import '../../core/api_client.dart';

/// Thin adapter around the application's existing authenticated API client.
/// No password, OTP or token is ever printed or persisted by these screens.
class ManagerApi {
  final String token;
  const ManagerApi(this.token);

  Future<dynamic> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final client = ApiClient();
    try {
      return await client.request(method, path, token: token, body: body);
    } finally {
      client.close();
    }
  }

  Future<Map<String, dynamic>> map(String path) async {
    final result = await request('GET', path);
    if (result is Map) return Map<String, dynamic>.from(result);
    throw const ApiException('Unexpected server response (object required).');
  }

  Future<List<Map<String, dynamic>>> list(String path) async {
    final result = await request('GET', path);
    if (result is List) {
      return result
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    throw const ApiException('Unexpected server response (list required).');
  }

  Future<void> put(String path, Map<String, dynamic> body) async {
    await request('PUT', path, body: body);
  }
}
