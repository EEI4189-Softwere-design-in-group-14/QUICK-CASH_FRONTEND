import 'package:flutter/material.dart';

import '../payment_success_screen.dart';
import 'collector_api.dart';
import 'collector_widgets.dart';

/// Only assigned loans and their payments are fetched. No all-tenant receipts.
/// QC_COLLECTOR_RECEIPT_CODES_V1: show live loan and confirmed payment codes.
class CollectorReceiptsPage extends StatefulWidget {
  final CollectorApi api;
  final int? initialLoanId;
  const CollectorReceiptsPage({
    super.key,
    required this.api,
    this.initialLoanId,
  });
  @override
  State<CollectorReceiptsPage> createState() => _CollectorReceiptsPageState();
}

class _CollectorReceiptsPageState extends State<CollectorReceiptsPage> {
  late Future<List<Map<String, dynamic>>> loanFuture;
  Future<List<Map<String, dynamic>>>? paymentFuture;
  int? selectedLoan;
  String query = '';
  final TextEditingController _searchController = TextEditingController();
  DateTime? from;
  DateTime? to;

  @override
  void initState() {
    super.initState();
    selectedLoan = widget.initialLoanId;
    loanFuture = widget.api.loans();
    if (selectedLoan != null) {
      paymentFuture = widget.api.payments(selectedLoan!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void changeLoan(int? loanId) {
    // Do not keep an old borrower's code or date filter after changing loans.
    _searchController.clear();
    setState(() {
      selectedLoan = loanId;
      query = '';
      from = null;
      to = null;
      paymentFuture = loanId == null ? null : widget.api.payments(loanId);
    });
  }

  void reload() => setState(() {
    loanFuture = widget.api.loans();
    if (selectedLoan != null) {
      paymentFuture = widget.api.payments(selectedLoan!);
    }
  });

  Future<void> chooseDate(bool start) async {
    final current = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: (start ? from : to) ?? current,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null && mounted) {
      setState(() {
        if (start) {
          from = d;
        } else {
          to = d;
        }
      });
    }
  }

  bool matches(Map<String, dynamic> row) {
    if ('${row['status']}'.toUpperCase() != 'ACCEPTED') return false;
    final searchMatch =
        '${row['paymentCode']} ${row['loanCode']} '
                '${row['collector']}'
            .toLowerCase()
            .contains(query);
    if (!searchMatch) return false;
    final date = DateTime.tryParse('${row['paymentDate'] ?? ''}');
    if (date == null) return from == null && to == null;
    final d = DateTime(date.year, date.month, date.day);
    if (from != null && d.isBefore(from!)) return false;
    if (to != null && d.isAfter(to!)) return false;
    return true;
  }

  Future<void> openReceipt(
    Map<String, dynamic> payment,
    String borrower,
  ) async {
    final id = CollectorStyle.id(payment['paymentId']);
    if (id == null) return;
    try {
      final receipt = await widget.api.receipt(id);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PaymentReceiptScreen(
            token: widget.api.token,
            payment: payment,
            borrowerName: CollectorStyle.value(
              receipt['borrowerName'],
              borrower,
            ),
            initialReceipt: receipt,
          ),
        ),
      );
    } catch (e) {
      if (mounted) CollectorStyle.message(context, 'Receipt unavailable: $e');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Receipts & payments'),
      actions: [IconButton(onPressed: reload, icon: const Icon(Icons.refresh))],
    ),
    body: ListView(
      padding: const EdgeInsets.all(15),
      children: [
        CollectorStyle.heading(
          'Confirmed receipts',
          'Choose a borrower by name, then filter payment dates',
        ),
        const SizedBox(height: 12),
        CollectorFuture<List<Map<String, dynamic>>>(
          future: loanFuture,
          retry: reload,
          builder: (loans) {
            final options = loans
                .where((e) => CollectorStyle.id(e['loanId']) != null)
                .toList();
            final validSelected =
                options.any(
                  (e) => CollectorStyle.id(e['loanId']) == selectedLoan,
                )
                ? selectedLoan
                : null;
            return DropdownButtonFormField<int>(
              initialValue: validSelected,
              decoration: const InputDecoration(
                labelText: 'Assigned borrower / loan',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final l in options)
                  DropdownMenuItem<int>(
                    value: CollectorStyle.id(l['loanId'])!,
                    child: Text(
                      '${CollectorStyle.value(l['borrowerName'])} · '
                      '${CollectorStyle.value(l['loanCode'])}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: changeLoan,
            );
          },
        ),
        const SizedBox(height: 10),
        // The actual loan code is visible without typing or guessing an ID.
        CollectorFuture<List<Map<String, dynamic>>>(
          future: loanFuture,
          retry: reload,
          builder: (loans) {
            final selected = loans
                .where(
                  (loan) => CollectorStyle.id(loan['loanId']) == selectedLoan,
                )
                .toList();
            if (selected.isEmpty) {
              return const SizedBox.shrink();
            }
            final loan = selected.first;
            return CollectorStyle.card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selected borrower & loan',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: CollectorStyle.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  CollectorStyle.row('Borrower', loan['borrowerName']),
                  const SizedBox(height: 4),
                  const Text(
                    'Loan Code (long-press to copy)',
                    style: TextStyle(color: CollectorStyle.muted),
                  ),
                  SelectableText(
                    CollectorStyle.value(loan['loanCode']),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: CollectorStyle.green,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => query = v.toLowerCase().trim()),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Payment code / loan code',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => chooseDate(true),
                child: Text(
                  from == null
                      ? 'From date'
                      : '${from!.year}-${from!.month.toString().padLeft(2, '0')}-${from!.day.toString().padLeft(2, '0')}',
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: () => chooseDate(false),
                child: Text(
                  to == null
                      ? 'To date'
                      : '${to!.year}-${to!.month.toString().padLeft(2, '0')}-${to!.day.toString().padLeft(2, '0')}',
                ),
              ),
            ),
          ],
        ),
        TextButton(
          onPressed: () => setState(() {
            from = null;
            to = null;
          }),
          child: const Text('Clear date filters'),
        ),
        // Only codes returned for this collector's assigned loan are shown.
        // Pending/failed payments must not be presented as confirmed receipts.
        if (paymentFuture != null) ...[
          CollectorFuture<List<Map<String, dynamic>>>(
            future: paymentFuture!,
            retry: reload,
            builder: (rows) {
              final codes = rows
                  .where(
                    (payment) =>
                        '${payment['status']}'.toUpperCase() == 'ACCEPTED',
                  )
                  .map(
                    (payment) =>
                        CollectorStyle.value(payment['paymentCode'], ''),
                  )
                  .where((code) => code.isNotEmpty)
                  .toSet()
                  .toList();
              return CollectorStyle.card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Confirmed Payment Codes (${codes.length})',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: CollectorStyle.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Tap a code to filter the receipts below.',
                      style: TextStyle(color: CollectorStyle.muted),
                    ),
                    const SizedBox(height: 10),
                    if (codes.isEmpty)
                      const Text(
                        'No confirmed payment codes for this loan yet.',
                        style: TextStyle(color: CollectorStyle.muted),
                      )
                    else
                      Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        children: [
                          for (final code in codes)
                            ChoiceChip(
                              label: Text(code),
                              selected: query == code.toLowerCase(),
                              onSelected: (_) {
                                final next = query == code.toLowerCase()
                                    ? ''
                                    : code;
                                _searchController.text = next;
                                setState(() {
                                  query = next.toLowerCase();
                                });
                              },
                            ),
                        ],
                      ),
                    if (query.isNotEmpty) ...[
                      const SizedBox(height: 7),
                      TextButton.icon(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            query = '';
                          });
                        },
                        icon: const Icon(Icons.clear),
                        label: const Text('Show all payments'),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 9),
        ],
        if (paymentFuture == null)
          CollectorStyle.empty(
            'Select an assigned borrower to see confirmed payments.',
          )
        else
          CollectorFuture<List<Map<String, dynamic>>>(
            future: paymentFuture!,
            retry: reload,
            builder: (rows) {
              final filteredRows = rows.where(matches).toList();
              if (filteredRows.isEmpty) {
                return CollectorStyle.empty(
                  'No server-confirmed payments match your filters.',
                );
              }
              return Column(
                children: [
                  for (final payment in filteredRows)
                    CollectorStyle.card(
                      child: Column(
                        children: [
                          CollectorStyle.row('Payment', payment['paymentCode']),
                          CollectorStyle.row('Date', payment['paymentDate']),
                          CollectorStyle.row('Collector', payment['collector']),
                          CollectorStyle.row(
                            'Amount',
                            CollectorStyle.money(payment['amount']),
                          ),
                          CollectorStyle.row('Status', payment['status']),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () async {
                                final loans = await loanFuture;
                                final selected = loans
                                    .where(
                                      (l) =>
                                          CollectorStyle.id(l['loanId']) ==
                                          selectedLoan,
                                    )
                                    .toList();
                                if (!mounted) return;
                                await openReceipt(
                                  payment,
                                  selected.isNotEmpty
                                      ? CollectorStyle.value(
                                          selected.first['borrowerName'],
                                        )
                                      : 'Borrower',
                                );
                              },
                              icon: const Icon(Icons.receipt_long_outlined),
                              label: const Text('View receipt / PDF'),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    ),
  );
}
