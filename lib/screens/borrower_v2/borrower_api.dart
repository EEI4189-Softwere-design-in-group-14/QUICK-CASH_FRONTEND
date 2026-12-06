import '../../core/api_client.dart';

/// Every request is authenticated with the logged-in borrower's JWT.
/// Only borrower-owned resource APIs are used. Never accept borrower IDs from UI.
class BorrowerApi {
  final UserSession session;
  const BorrowerApi(this.session);

  Future<dynamic> call(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final api = ApiClient();
    try {
      return await api.request(method, path, token: session.token, body: body);
    } finally {
      api.close();
    }
  }

  Map<String, dynamic> asMap(dynamic raw) {
    if (raw is Map) return Map<String, dynamic>.from(raw);
    throw const ApiException('Unexpected server response.');
  }

  List<Map<String, dynamic>> asList(dynamic raw) {
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    throw const ApiException('Unexpected server list response.');
  }

  Future<Map<String, dynamic>> dashboard() async =>
      asMap(await call('GET', '/borrower/dashboard'));
  Future<List<Map<String, dynamic>>> loans() async =>
      asList(await call('GET', '/borrower/loans'));
  Future<Map<String, dynamic>> loanDetails(int id) async =>
      asMap(await call('GET', '/borrower/loans/$id'));
  Future<List<Map<String, dynamic>>> installments(int id) async =>
      asList(await call('GET', '/borrower/loans/$id/installments'));
  Future<Map<String, dynamic>> repaymentSummary(int id) async =>
      asMap(await call('GET', '/borrower/loans/$id/repayment-summary'));
  Future<List<Map<String, dynamic>>> payments({int? loanId}) async => asList(
    await call(
      'GET',
      loanId == null
          ? '/borrower/payments'
          : '/borrower/loans/$loanId/payments',
    ),
  );
  Future<List<Map<String, dynamic>>> receipts() async =>
      asList(await call('GET', '/borrower/history/receipts'));
  Future<Map<String, dynamic>> receiptByPayment(int id) async =>
      asMap(await call('GET', '/receipts/payment/$id'));
  Future<List<Map<String, dynamic>>> notifications() async =>
      asList(await call('GET', '/notifications/my'));
  Future<Map<String, dynamic>> markRead(int id) async =>
      asMap(await call('PATCH', '/notifications/$id/read'));
  Future<Map<String, dynamic>> submitLoan(Map<String, dynamic> body) async =>
      asMap(await call('POST', '/borrower/loans', body: body));
}

bool borrowerHasOpenLoan(List<Map<String, dynamic>> loans) => loans.any((loan) {
  final status = '${loan['status'] ?? ''}'.toUpperCase();
  return status == 'PENDING' || status == 'APPROVED' || status == 'ACTIVE';
});

int? borrowerLoanId(Map<String, dynamic> loan) =>
    int.tryParse('${loan['loanId'] ?? ''}');
