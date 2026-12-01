import 'package:flutter/material.dart';

import '../core/api_client.dart';
import 'collector_borrower_search_screen.dart';
import 'daily_payment_collection_screen.dart';
import 'payment_success_screen.dart';

class CollectorDashboardSection extends StatefulWidget {
  final String token;

  const CollectorDashboardSection({super.key, required this.token});

  @override
  State<CollectorDashboardSection> createState() =>
      _CollectorDashboardSectionState();
}

class _CollectorDashboardSectionState extends State<CollectorDashboardSection> {
  static const Color primaryGreen = Color(0xFF087F5B);

  final ApiClient _api = ApiClient();

  late Future<dynamic> _dashboardFuture;
  late Future<dynamic> _loansFuture;
  late Future<dynamic> _dueSummaryFuture;
  late Future<dynamic> _dueListFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didUpdateWidget(covariant CollectorDashboardSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.token != widget.token) {
      _loadData();
    }
  }

  void _loadData() {
    _dashboardFuture = _api.request(
      'GET',
      '/collector/dashboard',
      token: widget.token,
    );

    _loansFuture = _api.request('GET', '/collector/loans', token: widget.token);

    _dueSummaryFuture = _api.request(
      'GET',
      '/collector/collections/due/summary',
      token: widget.token,
    );

    _dueListFuture = _api.request(
      'GET',
      '/collector/collections/due',
      token: widget.token,
    );
  }

  void _refresh() {
    if (!mounted) return;
    setState(_loadData);
  }

  @override
  void dispose() {
    _api.close();
    super.dispose();
  }

  String _money(dynamic value) {
    final amount = num.tryParse('$value');

    return amount == null ? 'LKR -' : 'LKR ${amount.toStringAsFixed(2)}';
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.bold,
          color: primaryGreen,
        ),
      ),
    );
  }

  Widget _metric(String title, String value, IconData icon) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: primaryGreen),
        title: Text(title),
        subtitle: Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _errorCard(String message, Object? error) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(message),
            const SizedBox(height: 8),
            Text(error.toString(), style: const TextStyle(color: Colors.red)),
            TextButton.icon(
              onPressed: _refresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loading() {
    return const Padding(
      padding: EdgeInsets.all(20),
      child: Center(child: CircularProgressIndicator()),
    );
  }

  Future<void> _collectPayment({int? loanId, String? borrowerName}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DailyPaymentCollectionScreen(
          token: widget.token,
          initialLoanId: loanId,
          initialBorrowerName: borrowerName,
        ),
      ),
    );

    _refresh();
  }

  Widget _buildDashboard() {
    return FutureBuilder<dynamic>(
      future: _dashboardFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _loading();
        }

        if (snapshot.hasError) {
          return _errorCard('Unable to load dashboard.', snapshot.error);
        }

        final data = snapshot.data;

        if (data is! Map) {
          return const Text('Invalid dashboard response.');
        }

        return Column(
          children: [
            _metric(
              'Assigned Active Loans',
              '${data['assignedActiveLoans'] ?? '-'}',
              Icons.assignment_outlined,
            ),
            _metric(
              "Today's Collections",
              _money(data['totalCollectedToday']),
              Icons.payments_outlined,
            ),
            _metric(
              "Today's Payment Count",
              '${data['todayPaymentCount'] ?? '-'}',
              Icons.receipt_long,
            ),
            _metric(
              'Outstanding Balance',
              _money(data['totalOutstandingBalance']),
              Icons.account_balance_wallet_outlined,
            ),
          ],
        );
      },
    );
  }

  Widget _buildAssignedLoans() {
    return FutureBuilder<dynamic>(
      future: _loansFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _loading();
        }

        if (snapshot.hasError) {
          return _errorCard('Unable to load assigned loans.', snapshot.error);
        }

        final data = snapshot.data;

        if (data is! List) {
          return const Text('Invalid assigned loans response.');
        }

        if (data.isEmpty) {
          return const Card(
            child: ListTile(title: Text('No assigned loans found.')),
          );
        }

        return Column(
          children: data.whereType<Map>().map((loan) {
            final loanId = int.tryParse('${loan['loanId']}');

            final borrowerName =
                '${loan['borrowerName'] ?? 'Unknown borrower'}';

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      borrowerName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Loan: ${loan['loanCode'] ?? '-'}'),
                    Text('Status: ${loan['status'] ?? '-'}'),
                    Text(
                      'Outstanding: '
                      '${_money(loan['outstandingBalance'])}',
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: loanId == null
                          ? null
                          : () => _collectPayment(
                              loanId: loanId,
                              borrowerName: borrowerName,
                            ),
                      icon: const Icon(Icons.payments),
                      label: const Text('Collect Payment'),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildDueSummary() {
    return FutureBuilder<dynamic>(
      future: _dueSummaryFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _loading();
        }

        if (snapshot.hasError) {
          return _errorCard(
            'Due collection summary unavailable.',
            snapshot.error,
          );
        }

        final data = snapshot.data;

        if (data is! Map) {
          return const Text('Invalid due summary response.');
        }

        return Column(
          children: [
            _metric(
              'Due Today (Installments)',
              '${data['dueOnDateCount'] ?? '-'}',
              Icons.today,
            ),
            _metric(
              'Overdue Installments',
              '${data['overdueCount'] ?? '-'}',
              Icons.warning_amber_outlined,
            ),
            _metric(
              'Total Remaining Due',
              _money(data['totalRemainingDue']),
              Icons.account_balance_wallet_outlined,
            ),
          ],
        );
      },
    );
  }

  Widget _buildDueList() {
    return FutureBuilder<dynamic>(
      future: _dueListFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _loading();
        }

        if (snapshot.hasError) {
          return _errorCard('Due collection list unavailable.', snapshot.error);
        }

        final data = snapshot.data;

        if (data is! List) {
          return const Text('Invalid due collection response.');
        }

        if (data.isEmpty) {
          return const Card(
            child: ListTile(title: Text('No due or overdue installments.')),
          );
        }

        return Column(
          children: data.whereType<Map>().map((item) {
            final overdue = item['dueStatus'] == 'OVERDUE';

            final loanId = int.tryParse('${item['loanId']}');

            final borrowerName =
                '${item['borrowerName'] ?? 'Unknown borrower'}';

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      borrowerName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('Loan: ${item['loanCode'] ?? '-'}'),
                    Text(
                      'Installment: '
                      '${item['installmentNumber'] ?? '-'}',
                    ),
                    Text('Due Date: ${item['dueDate'] ?? '-'}'),
                    Text(
                      'Remaining: '
                      '${_money(item['remainingAmount'])}',
                    ),
                    const SizedBox(height: 6),
                    Text(
                      overdue ? 'OVERDUE' : 'DUE TODAY',
                      style: TextStyle(
                        color: overdue ? Colors.red : primaryGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: loanId == null
                          ? null
                          : () => _collectPayment(
                              loanId: loanId,
                              borrowerName: borrowerName,
                            ),
                      icon: const Icon(Icons.payments),
                      label: const Text('Collect Payment'),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: primaryGreen,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Collector Dashboard',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Manage your daily collections.',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _refresh,
                  icon: const Icon(Icons.refresh, color: Colors.white),
                ),
              ],
            ),
          ),
        ),

        _sectionTitle('Collection Overview'),

        _buildDashboard(),

        _sectionTitle('Quick Actions'),

        ElevatedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const CollectorBorrowerSearchScreen(),
              ),
            );
          },
          icon: const Icon(Icons.search),
          label: const Text('Search Borrowers'),
        ),

        const SizedBox(height: 8),

        ElevatedButton.icon(
          onPressed: () => _collectPayment(),
          icon: const Icon(Icons.payments_outlined),
          label: const Text('Collect Daily Payment'),
        ),

        const SizedBox(height: 8),

        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PaymentReceiptLookupScreen(token: widget.token),
              ),
            );
          },
          icon: const Icon(Icons.receipt_long),
          label: const Text('Find Payment Receipt'),
        ),

        _sectionTitle('Assigned Loans'),

        _buildAssignedLoans(),

        _sectionTitle('Due Collection Summary'),

        _buildDueSummary(),

        _sectionTitle('Due and Overdue Collections'),

        _buildDueList(),
      ],
    );
  }
}
