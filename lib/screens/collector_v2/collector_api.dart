import '../../core/api_client.dart';

/// Centralized authorized Collector calls. All /collector endpoints enforce
/// collector role and assignment ownership on the Spring Boot server.
class CollectorApi {
  final String token;
  const CollectorApi(this.token);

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
    final data = await request('GET', path);
    if (data is Map) return Map<String, dynamic>.from(data);
    throw const ApiException('Unexpected response from server.');
  }

  Future<List<Map<String, dynamic>>> list(String path) async {
    final data = await request('GET', path);
    if (data is List) {
      return data
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
    }
    throw const ApiException('Unexpected list response from server.');
  }

  Future<Map<String, dynamic>> dashboard() => map('/collector/dashboard');
  Future<Map<String, dynamic>> dueSummary() =>
      map('/collector/collections/due/summary');
  Future<List<Map<String, dynamic>>> loans() => list('/collector/loans');
  Future<Map<String, dynamic>> loan(int id) => map('/collector/loans/$id');

  Future<Map<String, dynamic>> nextInstallment(int id) =>
      map('/collector/loans/$id/next-installment');
  Future<List<Map<String, dynamic>>> due() =>
      list('/collector/collections/due');
  Future<List<Map<String, dynamic>>> todayPayments() =>
      list('/collector/collections/today');
  Future<List<Map<String, dynamic>>> search(String query) => list(
    '/collector/borrowers/search?query=${Uri.encodeQueryComponent(query)}',
  );
  Future<List<Map<String, dynamic>>> payments(int loanId) =>
      list('/collector/payments/loan/$loanId');
  Future<List<Map<String, dynamic>>> followups(int loanId) =>
      list('/collector/loans/$loanId/follow-ups');
  Future<Map<String, dynamic>> receipt(int paymentId) =>
      map('/receipts/payment/$paymentId');

  Future<Map<String, dynamic>> pay(
    int loanId,
    double amount,
    String transactionId,
  ) async {
    final data = await request(
      'POST',
      '/collector/payments',
      body: {
        'loanId': loanId,
        'amount': amount,
        'clientTransactionId': transactionId,
      },
    );
    if (data is Map) return Map<String, dynamic>.from(data);
    throw const ApiException('Payment confirmation was not received.');
  }

  Future<Map<String, dynamic>> addFollowup(
    int loanId,
    String outcome,
    String note,
    String? nextDate,
  ) async {
    final data = await request(
      'POST',
      '/collector/loans/$loanId/follow-ups',
      body: {'outcome': outcome, 'note': note, 'nextFollowUpDate': ?nextDate},
    );
    if (data is Map) return Map<String, dynamic>.from(data);
    throw const ApiException('Follow-up could not be confirmed.');
  }
}
