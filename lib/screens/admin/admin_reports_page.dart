import 'package:flutter/material.dart';

import 'admin_api.dart';
import 'admin_widgets.dart';
import 'admin_loan_report_page.dart';

class AdminReportsPage extends StatefulWidget {
  final AdminApi api;
  const AdminReportsPage({super.key, required this.api});

  @override
  State<AdminReportsPage> createState() => _AdminReportsPageState();
}

class _AdminReportsPageState extends State<AdminReportsPage> {
  late Future<_ReportData> _reports = _load();
  String _query = '';

  Future<_ReportData> _load() async {
    final result = await Future.wait<dynamic>([
      widget.api.map('/manager/dashboard'),
      widget.api.list('/manager/reports/payments'),
      widget.api.list('/manager/borrowers'),
    ]);
    final borrowers = result[2] as List<Map<String, dynamic>>;
    final names = <int, String>{};
    final borrowerIds = <int, int>{};
    for (final borrower in borrowers) {
      final id = borrower['borrowerId'];
      final loanId = borrower['primaryLoanId'];
      if (id is num) borrowerIds[id.toInt()] = id.toInt();
      if (loanId is num) names[loanId.toInt()] = qcText(borrower['fullName']);
    }

    // Resolve historical loans accurately, without guessing from the loan code.
    // Bounded to 40 borrowers to avoid unbounded API fan-out in large portfolios.
    // A dedicated server-side payment report should replace this bridge later.
    if (borrowerIds.length <= 40) {
      final toFetch = borrowers.where((b) => b['borrowerId'] is num).toList();
      for (var start = 0; start < toFetch.length; start += 4) {
        final end = start + 4 < toFetch.length ? start + 4 : toFetch.length;
        final matches = await Future.wait(
          toFetch.sublist(start, end).map((borrower) async {
            try {
              final loans = await widget.api.list(
                '/manager/borrowers/${borrower['borrowerId']}/loans',
              );
              return (name: qcText(borrower['fullName']), loans: loans);
            } catch (_) {
              return (
                name: qcText(borrower['fullName']),
                loans: <Map<String, dynamic>>[],
              );
            }
          }),
        );
        for (final item in matches) {
          for (final loan in item.loans) {
            final id = loan['loanId'];
            if (id is num) names[id.toInt()] = item.name;
          }
        }
      }
    }

    return _ReportData(
      result[0] as Map<String, dynamic>,
      result[1] as List<Map<String, dynamic>>,
      names,
      borrowerIds.length > 40,
    );
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      qcPageTitle(
        'System reports',
        'Read-only loan portfolio and accepted payment records',
      ),
      qcLoad(_reports, (data) {
        final payments =
            data.payments.where((payment) {
              final loanId = payment['loanId'];
              final borrowerName = loanId is num
                  ? data.borrowerNames[loanId.toInt()]
                  : null;
              final query = _query.trim().toLowerCase();
              return query.isEmpty ||
                  [
                    borrowerName,
                    payment['loanCode'],
                    payment['collector'],
                    payment['paymentCode'],
                    payment['paymentDate'],
                    payment['status'],
                    payment['amount'],
                  ].any(
                    (value) => '${value ?? ''}'.toLowerCase().contains(query),
                  );
            }).toList()..sort(
              (a, b) => '${b['paymentDate'] ?? ''}'.compareTo(
                '${a['paymentDate'] ?? ''}',
              ),
            );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            qcCard(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Outstanding portfolio',
                    style: TextStyle(color: qcMuted),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    qcMoney(data.dashboard['totalOutstanding']),
                    style: const TextStyle(
                      fontSize: 27,
                      color: qcGreen,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Divider(height: 26),
                  qcDataRow(
                    'Disbursed',
                    qcMoney(data.dashboard['totalDisbursed']),
                  ),
                  qcDataRow(
                    'Collected',
                    qcMoney(data.dashboard['totalCollected']),
                  ),
                  qcDataRow('Borrowers', data.dashboard['totalBorrowers']),
                  qcDataRow('Total loans', data.dashboard['totalLoans']),
                  qcDataRow('Active loans', data.dashboard['activeLoans']),
                  qcDataRow(
                    'Pending applications',
                    data.dashboard['pendingLoans'],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AdminLoanReportPage(api: widget.api),
                ),
              ),
              icon: const Icon(Icons.account_balance_outlined),
              label: const Text('View active loan portfolio'),
            ),
            const SizedBox(height: 16),
            const Text(
              'Payment records',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                labelText: 'Borrower / Collector / Date / Loan',
                prefixIcon: Icon(Icons.search),
                helperText: 'Search by name or date; codes are optional.',
              ),
            ),
            const SizedBox(height: 12),
            if (data.limitedNames)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'Some older borrower names need a consolidated report API for larger datasets.',
                  style: TextStyle(fontSize: 12, color: qcMuted),
                ),
              ),
            if (payments.isEmpty) qcEmpty('No matching payments.'),
            for (final payment in payments)
              qcCard(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            qcMoney(payment['amount']),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: qcGreen,
                            ),
                          ),
                        ),
                        qcStatus(
                          qcText(payment['status'], fallback: 'UNKNOWN'),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    qcDataRow(
                      'Borrower',
                      payment['loanId'] is num
                          ? (data.borrowerNames[(payment['loanId'] as num)
                                    .toInt()] ??
                                'Not available from current API')
                          : 'Not available from current API',
                    ),
                    qcDataRow('Recorded by', payment['collector']),
                    qcDataRow('Payment date', qcDate(payment['paymentDate'])),
                    qcDataRow('Receipt / payment code', payment['paymentCode']),
                    qcDataRow('Loan reference', payment['loanCode']),
                  ],
                ),
              ),
          ],
        );
      }, retry: () => setState(() => _reports = _load())),
    ],
  );
}

class _ReportData {
  final Map<String, dynamic> dashboard;
  final List<Map<String, dynamic>> payments;
  final Map<int, String> borrowerNames;
  final bool limitedNames;
  const _ReportData(
    this.dashboard,
    this.payments,
    this.borrowerNames,
    this.limitedNames,
  );
}
