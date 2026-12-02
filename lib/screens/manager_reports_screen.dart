import 'package:flutter/material.dart';

import '../core/api_client.dart';

enum _ReportType {
  payments,
  activeLoans,
  borrowers,
  collectorPerformance,
  overdue,
}

class _ReportData {
  final List<Map<String, dynamic>> items;
  final Map<String, dynamic>? summary;
  const _ReportData(this.items, {this.summary});
}

class ManagerReportsScreen extends StatefulWidget {
  final String token;

  const ManagerReportsScreen({super.key, required this.token});

  @override
  State<ManagerReportsScreen> createState() => _ManagerReportsScreenState();
}

class _ManagerReportsScreenState extends State<ManagerReportsScreen> {
  static const Color primaryGreen = Color(0xFF087F5B);

  _ReportType _selected = _ReportType.payments;
  DateTimeRange? _dateRange;
  DateTime _performanceDate = DateTime.now();

  late Future<_ReportData> _report;

  @override
  void initState() {
    super.initState();
    _report = _loadReport();
  }

  String _date(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  String _money(Object? value) {
    final amount = num.tryParse('$value');

    if (amount == null) return 'LKR -';

    return 'LKR ${amount.toStringAsFixed(2)}';
  }

  String _display(Object? value) {
    if (value == null || '$value'.isEmpty) return '-';

    return '$value'.replaceAll('_', ' ');
  }

  Future<_ReportData> _loadReport() async {
    final api = ApiClient();

    try {
      String path;
      Map<String, dynamic>? summary;

      switch (_selected) {
        case _ReportType.payments:
          if (_dateRange == null) {
            path = '/manager/reports/payments';
          } else {
            path =
                '/manager/reports/payments/filter'
                '?from=${_date(_dateRange!.start)}'
                '&to=${_date(_dateRange!.end)}';
          }
          break;

        case _ReportType.activeLoans:
          path = '/manager/reports/active-loans';
          break;

        case _ReportType.borrowers:
          path = '/manager/reports/borrowers';
          break;
        case _ReportType.collectorPerformance:
          path =
              '/manager/collectors/performance?date=${_date(_performanceDate)}';
          break;
        case _ReportType.overdue:
          final asOf = _date(DateTime.now());
          path = '/manager/overdue/installments?asOf=$asOf';
          final response = await api.request(
            'GET',
            '/manager/overdue/summary?asOf=$asOf',
            token: widget.token,
          );
          if (response is! Map) {
            throw const ApiException('Invalid overdue summary response.');
          }
          summary = Map<String, dynamic>.from(response);
          break;
      }

      final result = await api.request('GET', path, token: widget.token);

      if (result is! List) {
        throw const ApiException('Unexpected report response.');
      }

      return _ReportData(
        result
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList(),
        summary: summary,
      );
    } finally {
      api.close();
    }
  }

  void _reload() {
    setState(() {
      _report = _loadReport();
    });
  }

  void _selectReport(_ReportType type) {
    if (_selected == type) return;

    setState(() {
      _selected = type;
      _report = _loadReport();
    });
  }

  Future<void> _chooseDateRange() async {
    final result = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
      helpText: 'Select Payment Report Dates',
    );

    if (!mounted || result == null) return;

    setState(() {
      _dateRange = result;
      _report = _loadReport();
    });
  }

  Future<void> _choosePerformanceDate() async {
    final result = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDate: _performanceDate,
      helpText: 'Select Collector Performance Date',
    );
    if (!mounted || result == null) return;
    setState(() {
      _performanceDate = result;
      _report = _loadReport();
    });
  }

  Widget _detail(String label, Object? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: const TextStyle(color: Colors.black54)),
          ),
          Expanded(
            flex: 3,
            child: Text(
              _display(value),
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentCard(Map<String, dynamic> item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _display(item['paymentCode']),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              _money(item['amount']),
              style: const TextStyle(
                color: primaryGreen,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            _detail('Loan Code', item['loanCode']),
            _detail('Collector', item['collector']),
            _detail('Status', item['status']),
            _detail('Source', item['source']),
            _detail('Payment Date', item['paymentDate']),
          ],
        ),
      ),
    );
  }

  Widget _loanCard(Map<String, dynamic> item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _detail('Loan Code', item['loanCode']),
            _detail('Borrower Code', item['borrowerCode']),
            _detail('Approved Amount', _money(item['approvedAmount'])),
            _detail('Outstanding', _money(item['outstandingBalance'])),
            _detail('Purpose', item['purpose']),
            _detail('Status', item['status']),
          ],
        ),
      ),
    );
  }

  Widget _borrowerCard(Map<String, dynamic> item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _detail('Borrower Code', item['borrowerCode']),
            _detail('Name', item['fullName']),
            _detail('Phone', item['phone']),
            _detail('Status', item['status']),
          ],
        ),
      ),
    );
  }

  Widget _reportCard(String title, List<Widget> rows) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            ...rows,
          ],
        ),
      ),
    );
  }

  Widget _collectorCard(Map<String, dynamic> item) {
    return _reportCard(_display(item['collectorName']), [
      _detail('Date', item['date']),
      _detail('Collector ID', item['collectorUserId']),
      _detail('Status', item['collectorStatus']),
      _detail('Currently assigned active loans', item['assignedActiveLoans']),
      _detail('Total collected', _money(item['totalCollected'])),
      _detail('Payment count', item['paymentCount']),
      _detail('Online payments', item['onlinePaymentCount']),
      _detail('Online collected', _money(item['onlineCollected'])),
      _detail('Offline payments', item['offlinePaymentCount']),
      _detail('Offline collected', _money(item['offlineCollected'])),
    ]);
  }

  String _agingLabel(Object? bucket) {
    return switch (bucket) {
      'DAYS_1_TO_7' => '1–7 days',
      'DAYS_8_TO_30' => '8–30 days',
      'DAYS_31_PLUS' => '31+ days',
      _ => _display(bucket),
    };
  }

  Widget _overdueCard(Map<String, dynamic> item) {
    return _reportCard(_display(item['loanCode']), [
      _detail('Borrower', item['borrowerName']),
      _detail('Collector', item['collectorName'] ?? 'Unassigned'),
      _detail('Installment', item['installmentNumber']),
      _detail('Due Date', item['dueDate']),
      _detail('Days Overdue', item['daysOverdue']),
      _detail('Aging Category', _agingLabel(item['agingBucket'])),
      _detail('Principal Due', _money(item['principalDue'])),
      if (item['interestDue'] != null)
        _detail('Interest Due', _money(item['interestDue'])),
      if (item['totalDue'] != null)
        _detail('Total Due', _money(item['totalDue'])),
      _detail('Paid', _money(item['paidAmount'])),
      _detail('Overdue Remaining', _money(item['remainingAmount'])),
    ]);
  }

  Widget _overdueSummary(Map<String, dynamic> summary) {
    return _reportCard('Overdue Summary', [
      _detail('As of', summary['asOfDate']),
      _detail('Overdue loans', summary['overdueLoanCount']),
      _detail('Overdue installments', summary['overdueInstallmentCount']),
      _detail('Total overdue', _money(summary['totalOverdueAmount'])),
      const Divider(),
      _detail('1–7 days (installments)', summary['days1To7Count']),
      _detail('1–7 days (amount)', _money(summary['days1To7Amount'])),
      _detail('8–30 days (installments)', summary['days8To30Count']),
      _detail('8–30 days (amount)', _money(summary['days8To30Amount'])),
      _detail('31+ days (installments)', summary['days31PlusCount']),
      _detail('31+ days (amount)', _money(summary['days31PlusAmount'])),
    ]);
  }

  Widget _buildResults(_ReportData report) {
    final items = report.items;
    if (items.isEmpty && report.summary == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: Text('No report records found.')),
        ),
      );
    }

    num acceptedTotal = 0;

    if (_selected == _ReportType.payments) {
      for (final payment in items) {
        if (payment['status'] == 'ACCEPTED') {
          acceptedTotal += num.tryParse('${payment['amount']}') ?? 0;
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (report.summary != null) _overdueSummary(report.summary!),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Records: ${items.length}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),

                if (_selected == _ReportType.payments) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Accepted Payment Total: '
                    '${_money(acceptedTotal)}',
                    style: const TextStyle(
                      color: primaryGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        if (items.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('No overdue installments found.'),
            ),
          ),
        ...items.map((item) {
          switch (_selected) {
            case _ReportType.payments:
              return _paymentCard(item);

            case _ReportType.activeLoans:
              return _loanCard(item);

            case _ReportType.borrowers:
              return _borrowerCard(item);
            case _ReportType.collectorPerformance:
              return _collectorCard(item);
            case _ReportType.overdue:
              return _overdueCard(item);
          }
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F6),
      appBar: AppBar(
        title: const Text('Manager Reports'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final next = _loadReport();

          setState(() {
            _report = next;
          });

          try {
            await next;
          } catch (_) {
            // FutureBuilder displays the error.
          }
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Business Reports',
              style: Theme.of(context).textTheme.titleLarge,
            ),

            const SizedBox(height: 12),

            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                ChoiceChip(
                  label: const Text('Payments'),
                  selected: _selected == _ReportType.payments,
                  onSelected: (_) {
                    _selectReport(_ReportType.payments);
                  },
                ),
                ChoiceChip(
                  label: const Text('Active Loans'),
                  selected: _selected == _ReportType.activeLoans,
                  onSelected: (_) {
                    _selectReport(_ReportType.activeLoans);
                  },
                ),
                ChoiceChip(
                  label: const Text('Borrowers'),
                  selected: _selected == _ReportType.borrowers,
                  onSelected: (_) {
                    _selectReport(_ReportType.borrowers);
                  },
                ),
                ChoiceChip(
                  label: const Text('Collector Performance'),
                  selected: _selected == _ReportType.collectorPerformance,
                  onSelected: (_) =>
                      _selectReport(_ReportType.collectorPerformance),
                ),
                ChoiceChip(
                  label: const Text('Overdue Loans'),
                  selected: _selected == _ReportType.overdue,
                  onSelected: (_) => _selectReport(_ReportType.overdue),
                ),
              ],
            ),

            const SizedBox(height: 12),

            if (_selected == _ReportType.payments)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      OutlinedButton.icon(
                        onPressed: _chooseDateRange,
                        icon: const Icon(Icons.date_range),
                        label: const Text('Filter Payments by Date'),
                      ),

                      if (_dateRange != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          '${_date(_dateRange!.start)} '
                          'to ${_date(_dateRange!.end)}',
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _dateRange = null;
                              _report = _loadReport();
                            });
                          },
                          child: const Text('Clear Filter'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 16),

            if (_selected == _ReportType.collectorPerformance)
              OutlinedButton.icon(
                onPressed: _choosePerformanceDate,
                icon: const Icon(Icons.calendar_today),
                label: Text('Performance date: ${_date(_performanceDate)}'),
              ),
            if (_selected == _ReportType.overdue)
              const Text(
                'Current overdue installments, grouped by aging category.',
              ),
            const SizedBox(height: 8),
            FutureBuilder<_ReportData>(
              future: _report,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text(
                            '${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                          if (_selected == _ReportType.collectorPerformance ||
                              _selected == _ReportType.overdue)
                            const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text(
                                'This report requires its updated backend API. '
                                'Check the backend version and your permissions.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: _reload,
                            child: const Text('Try Again'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return _buildResults(snapshot.data!);
              },
            ),
          ],
        ),
      ),
    );
  }
}
