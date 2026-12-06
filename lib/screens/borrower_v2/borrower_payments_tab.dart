import 'package:flutter/material.dart';

import 'borrower_api.dart';
import 'borrower_receipt_page.dart';
import 'borrower_widgets.dart';

class BorrowerPaymentsTab extends StatefulWidget {
  final BorrowerApi api;
  final int? selectedLoanId;
  const BorrowerPaymentsTab({
    super.key,
    required this.api,
    this.selectedLoanId,
  });
  @override
  State<BorrowerPaymentsTab> createState() => _BorrowerPaymentsTabState();
}

class _BorrowerPaymentsTabState extends State<BorrowerPaymentsTab> {
  late Future<List<Map<String, dynamic>>> paymentsFuture;
  late final Future<List<Map<String, dynamic>>> loansFuture = widget.api
      .loans();
  final search = TextEditingController();
  int? filterLoan;
  DateTimeRange? range;
  @override
  void initState() {
    super.initState();
    filterLoan = widget.selectedLoanId;
    paymentsFuture = widget.api.payments();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void reload() => setState(() => paymentsFuture = widget.api.payments());

  Future<void> pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2010),
      lastDate: now.add(const Duration(days: 1)),
      initialDateRange: range,
    );
    if (picked != null && mounted) setState(() => range = picked);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const BorrowerSection(
        'Payment history & receipts',
        subtitle: 'Only your payments. Collectors record actual payments.',
      ),
      BorrowerAsync<List<Map<String, dynamic>>>(
        future: loansFuture,
        builder: (loans) => DropdownButtonFormField<int?>(
          initialValue: filterLoan,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Filter my loan',
            border: OutlineInputBorder(),
            filled: true,
            fillColor: Colors.white,
          ),
          items: [
            const DropdownMenuItem<int?>(
              value: null,
              child: Text('All my loans'),
            ),
            for (final loan in loans)
              if (borrowerLoanId(loan) != null)
                DropdownMenuItem<int?>(
                  value: borrowerLoanId(loan),
                  child: Text('${loan['loanCode'] ?? 'Loan'}'),
                ),
          ],
          onChanged: (value) => setState(() => filterLoan = value),
        ),
      ),
      const SizedBox(height: 9),
      TextField(
        controller: search,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search),
          labelText: 'Payment reference',
          border: OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: pickRange,
              icon: const Icon(Icons.date_range),
              label: Text(
                range == null
                    ? 'Select dates'
                    : '${borrowerDate(range!.start)} to ${borrowerDate(range!.end)}',
              ),
            ),
          ),
          IconButton(
            tooltip: 'Clear dates',
            onPressed: range == null
                ? null
                : () => setState(() => range = null),
            icon: const Icon(Icons.clear),
          ),
          IconButton(
            tooltip: 'Refresh payments',
            onPressed: reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      const SizedBox(height: 8),
      BorrowerAsync<List<Map<String, dynamic>>>(
        future: paymentsFuture,
        builder: (all) {
          final q = search.text.trim().toLowerCase();
          final filtered =
              all.where((p) {
                if (filterLoan != null && borrowerLoanId(p) != filterLoan) {
                  return false;
                }
                if (q.isNotEmpty &&
                    !'${p['paymentCode'] ?? ''} ${p['loanCode'] ?? ''} ${p['paymentId'] ?? ''}'
                        .toLowerCase()
                        .contains(q)) {
                  return false;
                }
                if (range != null) {
                  final d = DateTime.tryParse('${p['paymentDate'] ?? ''}');
                  if (d == null) return false;
                  final day = DateTime(d.year, d.month, d.day);
                  if (day.isBefore(
                        DateTime(
                          range!.start.year,
                          range!.start.month,
                          range!.start.day,
                        ),
                      ) ||
                      day.isAfter(
                        DateTime(
                          range!.end.year,
                          range!.end.month,
                          range!.end.day,
                        ),
                      )) {
                    return false;
                  }
                }
                return true;
              }).toList()..sort(
                (a, b) => '${b['paymentDate'] ?? ''}'.compareTo(
                  '${a['paymentDate'] ?? ''}',
                ),
              );
          final accepted = filtered
              .where((p) => '${p['status']}'.toUpperCase() == 'ACCEPTED')
              .toList();
          final total = accepted.fold<double>(
            0,
            (a, p) =>
                a + (num.tryParse('${p['amount'] ?? 0}')?.toDouble() ?? 0),
          );
          return Column(
            children: [
              BorrowerPanel(
                child: Column(
                  children: [
                    BorrowerDataRow(
                      'Confirmed payments shown',
                      '${accepted.length}',
                    ),
                    BorrowerDataRow(
                      'Confirmed total shown',
                      borrowerMoney(total),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (filtered.isEmpty)
                const BorrowerPanel(
                  child: Text('No payments match the selected filters.'),
                ),
              for (final payment in filtered)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: BorrowerPanel(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                borrowerMoney(payment['amount']),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: qcGreen,
                                  fontSize: 19,
                                ),
                              ),
                            ),
                            BorrowerTag('${payment['status'] ?? 'UNKNOWN'}'),
                          ],
                        ),
                        BorrowerDataRow(
                          'Payment code',
                          borrowerLabel(payment['paymentCode']),
                        ),
                        BorrowerDataRow(
                          'Date',
                          borrowerDate(payment['paymentDate']),
                        ),
                        BorrowerDataRow(
                          'Remaining balance',
                          borrowerMoney(payment['balanceAfter']),
                        ),
                        if ('${payment['status']}'.toUpperCase() ==
                                'ACCEPTED' &&
                            borrowerPaymentId(payment) != null) ...[
                          const SizedBox(height: 7),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => borrowerOpen(
                                context,
                                BorrowerReceiptPage(
                                  api: widget.api,
                                  payment: payment,
                                ),
                              ),
                              icon: const Icon(Icons.picture_as_pdf_outlined),
                              label: const Text('View receipt / PDF'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}

int? borrowerPaymentId(Map<String, dynamic> payment) =>
    int.tryParse('${payment['paymentId'] ?? ''}');
