import 'package:flutter/material.dart';

import '../core/api_client.dart';

class ManagerCollectorAssignmentScreen extends StatefulWidget {
  final String token;

  const ManagerCollectorAssignmentScreen({super.key, required this.token});

  @override
  State<ManagerCollectorAssignmentScreen> createState() =>
      _ManagerCollectorAssignmentScreenState();
}

class _ManagerCollectorAssignmentScreenState
    extends State<ManagerCollectorAssignmentScreen> {
  static const Color primaryGreen = Color(0xFF087F5B);

  final ApiClient _api = ApiClient();

  late Future<dynamic> _loans;

  bool _busy = false;

  final Map<int, int> _confirmedAssignments = {};

  @override
  void initState() {
    super.initState();
    _loans = _loadLoans();
  }

  Future<dynamic> _loadLoans() {
    return _api.request(
      'GET',
      '/manager/reports/active-loans',
      token: widget.token,
    );
  }

  void _refresh() {
    setState(() {
      _loans = _loadLoans();
    });
  }

  String _money(dynamic value) {
    final amount = num.tryParse('$value');

    return amount == null ? 'LKR -' : 'LKR ${amount.toStringAsFixed(2)}';
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _assignCollector(Map loan) async {
    final loanId = int.tryParse('${loan['loanId']}');

    if (loanId == null || _busy) return;

    final formKey = GlobalKey<FormState>();

    String collectorInput = '';

    final collectorId = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Assign Collector'),

          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Loan: ${loan['loanCode'] ?? '-'}'),

                const SizedBox(height: 12),

                TextFormField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Collector User ID',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    collectorInput = value.trim();
                  },
                  validator: (value) {
                    final id = int.tryParse(value?.trim() ?? '');

                    if (id == null || id <= 0) {
                      return 'Enter a valid collector ID';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 12),

                const Text(
                  'Assigning a new collector will replace '
                  'any existing collector assignment.',
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),

            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) {
                  return;
                }

                Navigator.pop(dialogContext, int.parse(collectorInput));
              },
              child: const Text('Confirm Assignment'),
            ),
          ],
        );
      },
    );

    if (collectorId == null || !mounted) return;

    setState(() => _busy = true);

    try {
      final response = await _api.request(
        'PUT',
        '/manager/collector-assignments/loans/$loanId',
        token: widget.token,
        body: {'collectorUserId': collectorId},
      );

      if (!mounted) return;

      if (response is! Map ||
          int.tryParse('${response['assignedCollectorUserId']}') !=
              collectorId) {
        throw const ApiException('Assignment could not be confirmed.');
      }

      setState(() {
        _confirmedAssignments[loanId] = collectorId;
      });

      _message('Collector assignment successful.');

      _refresh();
    } catch (error) {
      if (!mounted) return;

      _message(error.toString());
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  void dispose() {
    _api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Collector Assignments'),
        actions: [
          IconButton(
            onPressed: _busy ? null : _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: FutureBuilder<dynamic>(
        future: _loans,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: _refresh,
                child: Text('${snapshot.error}\nTap to retry'),
              ),
            );
          }

          final data = snapshot.data;

          if (data is! List) {
            return const Center(child: Text('Invalid loan response.'));
          }

          final loans = data.whereType<Map>().toList();

          if (loans.isEmpty) {
            return const Center(child: Text('No active loans found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: loans.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Card(
                  color: primaryGreen,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Assign Collectors',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          '${loans.length} active loans',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final loan = loans[index - 1];

              final loanId = int.tryParse('${loan['loanId']}');

              final confirmed = _confirmedAssignments[loanId];

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${loan['loanCode'] ?? '-'}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Borrower: '
                        '${loan['borrowerCode'] ?? '-'}',
                      ),

                      Text(
                        'Approved Amount: '
                        '${_money(loan['approvedAmount'])}',
                      ),

                      Text(
                        'Outstanding: '
                        '${_money(loan['outstandingBalance'])}',
                      ),

                      Text('Status: ${loan['status'] ?? '-'}'),

                      const SizedBox(height: 8),

                      Text(
                        confirmed == null
                            ? 'Current collector: '
                                  'Not provided by API'
                            : 'Last confirmed collector ID: '
                                  '$confirmed',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 12),

                      ElevatedButton.icon(
                        onPressed: _busy ? null : () => _assignCollector(loan),
                        icon: const Icon(Icons.person_add),
                        label: const Text('Assign / Reassign Collector'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
