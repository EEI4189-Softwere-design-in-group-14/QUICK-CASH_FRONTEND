import '../../core/api_client.dart';

/// Every request is authenticated with the logged-in borrower's JWT.
/// Only borrower-owned resource APIs are used. Never accept borrower IDs from UI.
class BorrowerApi {
  final UserSession session;
  const BorrowerApi(this.session);

  Future<dynamic> call(String method, String path, {Map<String, dynamic>? body}) async {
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
      return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    throw const ApiException('Unexpected server list response.');
  }

  Future<Map<String, dynamic>> dashboard() async => asMap(await call('GET', '/borrower/dashboard'));
  Future<List<Map<String, dynamic>>> loans() async => asList(await call('GET', '/borrower/loans'));
  Future<Map<String, dynamic>> loanDetails(int id) async => asMap(await call('GET', '/borrower/loans/$id'));
  Future<List<Map<String, dynamic>>> installments(int id) async => asList(await call('GET', '/borrower/loans/$id/installments'));
  Future<Map<String, dynamic>> repaymentSummary(int id) async => asMap(await call('GET', '/borrower/loans/$id/repayment-summary'));
  Future<List<Map<String, dynamic>>> payments({int? loanId}) async => asList(await call('GET', loanId == null ? '/borrower/payments' : '/borrower/loans/$loanId/payments'));
  Future<List<Map<String, dynamic>>> receipts() async => asList(await call('GET', '/borrower/history/receipts'));
  Future<Map<String, dynamic>> receiptByPayment(int id) async => asMap(await call('GET', '/receipts/payment/$id'));
  Future<List<Map<String, dynamic>>> notifications() async => asList(await call('GET', '/notifications/my'));
  Future<Map<String, dynamic>> markRead(int id) async => asMap(await call('PATCH', '/notifications/$id/read'));
  Future<Map<String, dynamic>> submitLoan(Map<String, dynamic> body) async => asMap(await call('POST', '/borrower/loans', body: body));

  // Borrower V2 additions. The server identifies the borrower from the JWT.
  Future<Map<String, dynamic>> loanTerms(int id) async =>
      asMap(await call('GET', '/borrower/loans/$id/terms'));
  Future<Map<String, dynamic>> decideTerms(int id, String decision,
          String termsHash, {String? reason}) async =>
      asMap(await call('POST', '/borrower/loans/$id/terms/decision', body: {
        'decision': decision, 'termsHash': termsHash,
        if (reason != null) 'reason': reason,
      }));
  Future<void> cancelLoan(int id, String reason) async {
    await call('POST', '/borrower/loans/$id/cancel', body: {'reason': reason});
  }
  Future<Map<String, dynamic>> profile() async =>
      asMap(await call('GET', '/borrower/profile'));
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> body) async =>
      asMap(await call('PUT', '/borrower/profile', body: body));
  Future<void> changePassword(String currentPassword, String newPassword) async {
    await call('POST', '/borrower/profile/change-password', body: {
      'currentPassword': currentPassword, 'newPassword': newPassword,
    });
  }
  Future<Map<String, dynamic>> notificationSettings() async =>
      asMap(await call('GET', '/borrower/notification-settings'));
  Future<Map<String, dynamic>> saveNotificationSettings(Map<String, dynamic> body) async =>
      asMap(await call('PUT', '/borrower/notification-settings', body: body));
  Future<List<Map<String, dynamic>>> complaints() async =>
      asList(await call('GET', '/borrower/complaints'));
  Future<Map<String, dynamic>> submitComplaint(Map<String, dynamic> body) async =>
      asMap(await call('POST', '/borrower/complaints', body: body));

}

bool borrowerHasOpenLoan(List<Map<String, dynamic>> loans) => loans.any((loan) {
  final status = '${loan['status'] ?? ''}'.toUpperCase();
  return status == 'PENDING' || status == 'APPROVED' || status == 'ACTIVE';
});

int? borrowerLoanId(Map<String, dynamic> loan) => int.tryParse('${loan['loanId'] ?? ''}');
