import 'package:flutter/material.dart';

import '../core/api_client.dart';

enum ReviewType { loans, borrowers }

class ManagerReviewScreen extends StatefulWidget {
  final String token;
  final ReviewType type;

  const ManagerReviewScreen({
    super.key,
    required this.token,
    required this.type,
  });

  @override
  State<ManagerReviewScreen> createState() => _ManagerReviewScreenState();
}

class _ManagerReviewScreenState extends State<ManagerReviewScreen> {
  late Future<dynamic> _items;

  bool _busy = false;
  bool _changed = false;

  static const bool _dailyBackendEnabled = bool.fromEnvironment(
    'DAILY_FIXED_REPAYMENTS_ENABLED',
    defaultValue: false,
  );

  String get _resource =>
      widget.type == ReviewType.loans ? '/manager/loans' : '/manager/borrowers';

  @override
  void initState() {
    super.initState();
    _items = _load();
  }

  Future<dynamic> _load() async {
    final api = ApiClient();

    try {
      return await api.request(
        'GET',
        '$_resource/pending',
        token: widget.token,
      );
    } finally {
      api.close();
    }
  }

  void _reload() {
    setState(() => _items = _load());
  }

  Future<void> _perform(String path, {Map<String, dynamic>? body}) async {
    setState(() => _busy = true);

    final api = ApiClient();

    try {
      await api.request('PUT', path, token: widget.token, body: body);

      if (!mounted) return;

      _changed = true;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Action completed successfully')),
      );

      _reload();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      api.close();

      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _reviewBorrower(Map item, bool approve) async {
    final id = item['borrowerId'];

    if (id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(approve ? 'Approve borrower?' : 'Reject borrower?'),
        content: Text(
          '${item['fullName'] ?? 'This borrower'} will be '
          '${approve ? 'approved' : 'rejected'}. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await _perform('$_resource/$id/${approve ? 'approve' : 'reject'}');
  }

  int? _parseCents(String value) {
    final text = value.trim();

    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) {
      return null;
    }

    final amount = double.tryParse(text);

    if (amount == null || !amount.isFinite) {
      return null;
    }

    return (amount * 100).round();
  }

  String _money(int cents) {
    return 'LKR ${(cents / 100).toStringAsFixed(2)}';
  }

  Future<void> _reviewLoan(Map item, bool approve) async {
    final id = item['loanId'];

    if (id == null) return;

    final requestedAmount = double.tryParse('${item['requestedAmount'] ?? ''}');

    String amountText = requestedAmount?.toStringAsFixed(2) ?? '';

    String interestText = '';
    String totalText = '';
    String daysText = '';
    String reasonText = '';

    String repaymentPlan = 'MONTHLY';

    final formKey = GlobalKey<FormState>();

    final body = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isDaily = repaymentPlan == 'DAILY_FIXED_TOTAL';

            final principal = _parseCents(amountText);
            final total = _parseCents(totalText);
            final days = int.tryParse(daysText.trim());

            Widget repaymentPreview = const SizedBox.shrink();

            if (isDaily &&
                principal != null &&
                principal > 0 &&
                total != null &&
                total >= principal &&
                days != null &&
                days > 0) {
              final interestAmount = total - principal;

              final interestRate = interestAmount / principal * 100;

              final dailyInstallment = total ~/ days;

              final finalInstallment = total - dailyInstallment * (days - 1);

              repaymentPreview = Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Repayment Summary',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Divider(),

                      _summaryRow('Approved amount', _money(principal)),

                      _summaryRow('Interest amount', _money(interestAmount)),

                      _summaryRow(
                        'Interest rate',
                        '${interestRate.toStringAsFixed(2)}%',
                      ),

                      _summaryRow('Total repayment', _money(total)),

                      _summaryRow('Repayment period', '$days days'),

                      _summaryRow(
                        'Daily installment',
                        _money(dailyInstallment),
                      ),

                      _summaryRow(
                        'Final installment',
                        _money(finalInstallment),
                      ),
                    ],
                  ),
                ),
              );
            }

            return AlertDialog(
              title: Text(approve ? 'Approve Loan' : 'Reject Loan'),
              content: SizedBox(
                width: 440,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${item['loanCode'] ?? 'Loan'}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),

                        Text('Purpose: ${item['purpose'] ?? '-'}'),

                        Text(
                          'Requested: LKR '
                          '${item['requestedAmount'] ?? '-'}',
                        ),

                        const SizedBox(height: 18),

                        if (approve) ...[
                          TextFormField(
                            initialValue: amountText,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Approved amount (LKR)',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.payments_outlined),
                            ),
                            onChanged: (value) {
                              setDialogState(() {
                                amountText = value;
                              });
                            },
                            validator: (value) {
                              final cents = _parseCents(value ?? '');

                              if (cents == null || cents < 100) {
                                return 'Enter a valid amount';
                              }

                              if (requestedAmount != null &&
                                  cents / 100 > requestedAmount) {
                                return 'Cannot exceed requested amount';
                              }

                              return null;
                            },
                          ),

                          const SizedBox(height: 16),

                          DropdownButtonFormField<String>(
                            initialValue: repaymentPlan,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Repayment Plan',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.calendar_month),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'MONTHLY',
                                child: Text('Monthly Repayment'),
                              ),
                              DropdownMenuItem(
                                value: 'DAILY_FIXED_TOTAL',
                                child: Text('Daily Fixed Repayment'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value == null) return;

                              setDialogState(() {
                                repaymentPlan = value;
                              });
                            },
                          ),

                          const SizedBox(height: 16),

                          if (!isDaily)
                            TextFormField(
                              key: const ValueKey('monthly-interest'),
                              initialValue: interestText,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: const InputDecoration(
                                labelText: 'Interest Rate (%)',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.percent),
                              ),
                              onChanged: (value) {
                                interestText = value;
                              },
                              validator: (value) {
                                final rate = double.tryParse(
                                  (value ?? '').trim(),
                                );

                                if (rate == null ||
                                    !rate.isFinite ||
                                    rate < 0) {
                                  return 'Enter a valid interest rate';
                                }

                                return null;
                              },
                            ),

                          if (isDaily) ...[
                            TextFormField(
                              key: const ValueKey('total-repayment'),
                              initialValue: totalText,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: const InputDecoration(
                                labelText: 'Total Repayment (LKR)',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.account_balance_wallet),
                              ),
                              onChanged: (value) {
                                setDialogState(() {
                                  totalText = value;
                                });
                              },
                              validator: (value) {
                                final totalCents = _parseCents(value ?? '');

                                final approvedCents = _parseCents(amountText);

                                if (totalCents == null || totalCents <= 0) {
                                  return 'Enter a valid total';
                                }

                                if (approvedCents != null &&
                                    totalCents < approvedCents) {
                                  return 'Total cannot be below approved amount';
                                }

                                return null;
                              },
                            ),

                            const SizedBox(height: 16),

                            TextFormField(
                              key: const ValueKey('repayment-days'),
                              initialValue: daysText,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Repayment Days',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.date_range),
                              ),
                              onChanged: (value) {
                                setDialogState(() {
                                  daysText = value;
                                });
                              },
                              validator: (value) {
                                final numberOfDays = int.tryParse(
                                  (value ?? '').trim(),
                                );

                                if (numberOfDays == null || numberOfDays <= 0) {
                                  return 'Enter valid repayment days';
                                }

                                final totalCents = _parseCents(totalText);

                                if (totalCents != null &&
                                    totalCents < numberOfDays) {
                                  return 'Repayment period is too large';
                                }

                                return null;
                              },
                            ),

                            const SizedBox(height: 16),

                            repaymentPreview,

                            if (!_dailyBackendEnabled)
                              const Padding(
                                padding: EdgeInsets.only(top: 12),
                                child: Text(
                                  'Preview only. Daily repayment '
                                  'approval requires the updated '
                                  'backend API.',
                                  style: TextStyle(color: Colors.orange),
                                ),
                              ),
                          ],
                        ] else
                          TextFormField(
                            initialValue: reasonText,
                            decoration: const InputDecoration(
                              labelText: 'Rejection Reason',
                              border: OutlineInputBorder(),
                            ),
                            maxLength: 500,
                            maxLines: 3,
                            onChanged: (value) {
                              reasonText = value;
                            },
                            validator: (value) {
                              if ((value ?? '').trim().isEmpty) {
                                return 'Reason required';
                              }

                              return null;
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),

                FilledButton(
                  onPressed: approve && isDaily && !_dailyBackendEnabled
                      ? null
                      : () {
                          if (!formKey.currentState!.validate()) {
                            return;
                          }

                          if (!approve) {
                            Navigator.pop(dialogContext, <String, dynamic>{
                              'reason': reasonText.trim(),
                            });

                            return;
                          }

                          if (isDaily) {
                            Navigator.pop(dialogContext, <String, dynamic>{
                              'approvedAmount': double.parse(amountText.trim()),
                              'repaymentPlanType': 'DAILY_FIXED_TOTAL',
                              'totalRepaymentAmount': double.parse(
                                totalText.trim(),
                              ),
                              'repaymentDays': int.parse(daysText.trim()),
                            });
                          } else {
                            Navigator.pop(dialogContext, <String, dynamic>{
                              'approvedAmount': double.parse(amountText.trim()),
                              'interestRate': double.parse(interestText.trim()),
                            });
                          }
                        },
                  child: Text(approve ? 'Approve' : 'Reject'),
                ),
              ],
            );
          },
        );
      },
    );

    if (body == null || !mounted) return;

    await _perform(
      '$_resource/$id/${approve ? 'approve' : 'reject'}',
      body: body,
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loans = widget.type == ReviewType.loans;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.of(context).pop(_changed);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(loans ? 'Pending Loans' : 'Pending Borrowers'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context, _changed),
          ),
          actions: [
            IconButton(
              onPressed: _busy ? null : _reload,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: FutureBuilder<dynamic>(
          future: _items,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        snapshot.error.toString(),
                        textAlign: TextAlign.center,
                      ),
                      TextButton(
                        onPressed: _reload,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final items = snapshot.data;

            if (items is! List) {
              return const Center(child: Text('Unexpected response'));
            }

            if (items.isEmpty) {
              return const Center(child: Text('No pending applications'));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];

                if (item is! Map) {
                  return const SizedBox.shrink();
                }

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${item[loans ? 'loanCode' : 'fullName'] ?? 'Application'}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),

                        const SizedBox(height: 7),

                        Text(
                          loans
                              ? 'Amount: LKR ${item['requestedAmount'] ?? '-'}'
                                    '\nPurpose: ${item['purpose'] ?? '-'}'
                                    '\nBorrower: ${item['borrowerCode'] ?? '-'}'
                              : 'Email: ${item['email'] ?? '-'}'
                                    '\nPhone: ${item['phone'] ?? '-'}'
                                    '\nNIC: ${item['nic'] ?? '-'}',
                        ),

                        const SizedBox(height: 12),

                        Wrap(
                          spacing: 8,
                          children: [
                            FilledButton.icon(
                              onPressed: _busy
                                  ? null
                                  : () => loans
                                        ? _reviewLoan(item, true)
                                        : _reviewBorrower(item, true),
                              icon: const Icon(Icons.check),
                              label: const Text('Approve'),
                            ),

                            OutlinedButton.icon(
                              onPressed: _busy
                                  ? null
                                  : () => loans
                                        ? _reviewLoan(item, false)
                                        : _reviewBorrower(item, false),
                              icon: const Icon(Icons.close),
                              label: const Text('Reject'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
