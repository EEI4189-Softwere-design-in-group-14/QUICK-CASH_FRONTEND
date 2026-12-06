import 'package:flutter/material.dart';

import 'manager_api.dart';
import 'manager_kit.dart';
import 'manager_payment_detail.dart';

class ManagerPaymentsPage extends StatefulWidget {
  final ManagerApi api;
  const ManagerPaymentsPage({super.key, required this.api});
  @override
  State<ManagerPaymentsPage> createState() => _ManagerPaymentsPageState();
}

class _ManagerPaymentsPageState extends State<ManagerPaymentsPage> {
  final search = TextEditingController();
  late Future<List<Map<String, dynamic>>> borrowers;
  late Future<List<Map<String, dynamic>>> payments;
  int borrowerId = -1;
  String borrowerName = '';
  DateTime? from;
  DateTime? to;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void load() {
    borrowers = widget.api.list('/manager/borrowers');
    payments = widget.api.list(
      borrowerId < 0
          ? '/manager/reports/payments'
          : '/manager/borrowers/$borrowerId/payments',
    );
  }

  void refresh() => setState(load);

  Future<void> pickDate(bool start) async {
    final date = await showDatePicker(
      context: context,
      initialDate: (start ? from : to) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return;
    setState(() {
      if (start) {
        from = date;
      } else {
        to = date;
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: managerCanvas,
    appBar: AppBar(
      title: const Text('Payments & receipts'),
      actions: [
        IconButton(icon: const Icon(Icons.refresh), onPressed: refresh),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(15),
      children: [
        mTitle(
          'Find payment records',
          subtitle: 'Choose borrower for accurate name + full payment history',
        ),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: borrowers,
          builder: (context, snap) {
            if (!snap.hasData && !snap.hasError) return mWait();
            if (snap.hasError) return mFailure(snap.error!, refresh);
            final options = snap.data!;
            return DropdownButtonFormField<int>(
              isExpanded: true,
              initialValue: borrowerId,
              decoration: const InputDecoration(
                labelText: 'Borrower',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<int>(
                  value: -1,
                  child: Text('All payments'),
                ),
                ...options.map(
                  (b) => DropdownMenuItem<int>(
                    value: int.tryParse('${b['borrowerId']}') ?? -2,
                    child: Text(
                      '${mText(b, 'fullName')} · ${mMask('${b['nic'] ?? ''}')}',
                    ),
                  ),
                ),
              ],
              onChanged: (id) {
                if (id == null) return;
                final name = id < 0
                    ? ''
                    : options
                          .where((b) => '${b['borrowerId']}' == '$id')
                          .map((b) => mText(b, 'fullName'))
                          .first;
                setState(() {
                  borrowerId = id;
                  borrowerName = name;
                  load();
                });
              },
            );
          },
        ),
        const SizedBox(height: 12),
        TextField(
          controller: search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Collector / receipt / loan code',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 9),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => pickDate(true),
                child: Text(
                  'From ${from == null ? 'any' : mDate(from!.toIso8601String())}',
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: () => pickDate(false),
                child: Text(
                  'To ${to == null ? 'any' : mDate(to!.toIso8601String())}',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: payments,
          builder: (context, snap) {
            if (!snap.hasData && !snap.hasError) return mWait();
            if (snap.hasError) return mFailure(snap.error!, refresh);
            final q = search.text.toLowerCase().trim();
            final filtered = snap.data!.where((p) {
              final date = DateTime.tryParse('${p['paymentDate']}');
              if (date != null) {
                if (from != null &&
                    date.isBefore(
                      DateTime(from!.year, from!.month, from!.day),
                    )) {
                  return false;
                }
                if (to != null &&
                    date.isAfter(
                      DateTime(to!.year, to!.month, to!.day, 23, 59, 59),
                    )) {
                  return false;
                }
              }
              final hay =
                  '${p['paymentCode']} ${p['loanCode']} '
                          '${p['collector']} ${p['amount']} ${p['source']}'
                      .toLowerCase();
              return hay.contains(q);
            }).toList();
            if (filtered.isEmpty) {
              return mEmpty('No payments match these filters.');
            }
            return Column(
              children: [
                if (borrowerId == -1)
                  mCard(
                    child: const Text(
                      'For accurate borrower names on historic payments, select a borrower. '
                      'The global payment API currently returns loan code and collector, '
                      'but does not include borrower name.',
                    ),
                  ),
                ...filtered.map(
                  (p) => mCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        borrowerName.isNotEmpty
                            ? borrowerName
                            : 'Loan ${mText(p, 'loanCode')}',
                      ),
                      subtitle: Text(
                        '${mMoney(p['amount'])} · Collector ${mText(p, 'collector')}\n'
                        '${mDate(p['paymentDate'])} · ${mText(p, 'paymentCode')}\n'
                        '${mText(p, 'status')} · ${mText(p, 'source')}',
                      ),
                      isThreeLine: true,
                      trailing: const Icon(Icons.receipt_long_outlined),
                      onTap: () => mOpen(
                        context,
                        ManagerPaymentDetail(api: widget.api, payment: p),
                      ),
                    ),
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
