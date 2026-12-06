import 'package:flutter/material.dart';

import 'admin_api.dart';
import 'admin_widgets.dart';

class AdminLoanReportPage extends StatefulWidget {
  final AdminApi api;
  const AdminLoanReportPage({super.key, required this.api});

  @override
  State<AdminLoanReportPage> createState() => _AdminLoanReportPageState();
}

class _AdminLoanReportPageState extends State<AdminLoanReportPage> {
  late Future<({List<Map<String, dynamic>> loans, Map<int, String> names})>
  _data = _load();
  String _query = '';

  Future<({List<Map<String, dynamic>> loans, Map<int, String> names})>
  _load() async {
    final data = await Future.wait<dynamic>([
      widget.api.list('/manager/reports/active-loans'),
      widget.api.list('/manager/borrowers'),
    ]);
    final names = <int, String>{};
    for (final borrower in data[1] as List<Map<String, dynamic>>) {
      final id = borrower['borrowerId'];
      if (id is num) names[id.toInt()] = qcText(borrower['fullName']);
    }
    return (loans: data[0] as List<Map<String, dynamic>>, names: names);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: qcBackground,
    appBar: AppBar(title: const Text('Active loan portfolio')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        qcPageTitle(
          'Active loans',
          'Select records by borrower name, not a memorized loan ID',
        ),
        TextField(
          onChanged: (value) => setState(() => _query = value),
          decoration: const InputDecoration(
            labelText: 'Search borrower or loan reference',
            prefixIcon: Icon(Icons.search_outlined),
          ),
        ),
        const SizedBox(height: 12),
        qcLoad(_data, (data) {
          final visible = data.loans.where((loan) {
            final borrowerId = loan['borrowerId'];
            final name = borrowerId is num
                ? data.names[borrowerId.toInt()]
                : null;
            return [name, loan['loanCode'], loan['borrowerCode']].any(
              (v) => '${v ?? ''}'.toLowerCase().contains(
                _query.toLowerCase().trim(),
              ),
            );
          }).toList();
          if (visible.isEmpty) return qcEmpty('No matching active loans.');
          return Column(
            children: visible.map((loan) {
              final id = loan['borrowerId'];
              final name = id is num ? data.names[id.toInt()] : null;
              return qcCard(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name ?? 'Borrower name unavailable',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 6),
                    qcStatus(qcText(loan['status'])),
                    const Divider(height: 20),
                    qcDataRow(
                      'Approved amount',
                      qcMoney(loan['approvedAmount']),
                    ),
                    qcDataRow(
                      'Outstanding',
                      qcMoney(loan['outstandingBalance']),
                    ),
                    qcDataRow('Loan reference', loan['loanCode']),
                  ],
                ),
              );
            }).toList(),
          );
        }, retry: () => setState(() => _data = _load())),
      ],
    ),
  );
}
