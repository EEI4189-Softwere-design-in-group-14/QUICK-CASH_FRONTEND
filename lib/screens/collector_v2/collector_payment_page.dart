import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../payment_success_screen.dart';
import 'collector_api.dart';
import 'collector_widgets.dart';

/// Online-only payment: the selected loan ID is immutable and came from the
/// authenticated collector's assigned-loan API. Does not fake offline saves.
class CollectorPaymentPage extends StatefulWidget {
  final CollectorApi api;
  final Map<String, dynamic> loan;
  const CollectorPaymentPage({
    super.key,
    required this.api,
    required this.loan,
  });
  @override
  State<CollectorPaymentPage> createState() => _CollectorPaymentPageState();
}

class _CollectorPaymentPageState extends State<CollectorPaymentPage> {
  final amount = TextEditingController();
  final form = GlobalKey<FormState>();
  String type = 'Partial';
  late Future<List<Map<String, dynamic>>> dueItems;
  bool busy = false;
  String? error;
  ({int loanId, double value, String id})? attempted;

  @override
  void initState() {
    super.initState();
    dueItems = widget.api.due();
  }

  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  String uniqueId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    final suffix = bytes.map((v) => v.toRadixString(16).padLeft(2, '0')).join();
    return 'QC-${DateTime.now().microsecondsSinceEpoch}-$suffix';
  }

  Future<void> review() async {
    final loanId = CollectorStyle.id(widget.loan['loanId']);
    if (loanId == null) {
      setState(() => error = 'A verified assigned loan is required.');
      return;
    }
    if (busy) return;
    if (attempted != null) {
      await send(); // Do not generate a fresh ID after an uncertain request.
      return;
    }
    if (!form.currentState!.validate()) return;
    final value = double.parse(amount.text.trim());
    final accepted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Review cash payment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Borrower: ${CollectorStyle.value(widget.loan['borrowerName'])}',
            ),
            Text('Loan: ${CollectorStyle.value(widget.loan['loanCode'])}'),
            Text('Received: ${CollectorStyle.money(value)}'),
            Text('Type: $type'),
            const Text('Method: Cash'),
            const SizedBox(height: 12),
            const Text(
              'Only confirm after receiving cash. Payments cannot be deleted.',
              style: TextStyle(color: Colors.deepOrange),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm & save'),
          ),
        ],
      ),
    );
    if (accepted != true || !mounted) return;
    setState(() => attempted = (loanId: loanId, value: value, id: uniqueId()));
    await send();
  }

  Future<void> send() async {
    final previous = attempted;
    if (previous == null || busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final payment = await widget.api.pay(
        previous.loanId,
        previous.value,
        previous.id,
      );
      if ('${payment['status']}'.toUpperCase() != 'ACCEPTED' ||
          CollectorStyle.id(payment['paymentId']) == null) {
        throw const ApiException('Server did not confirm payment acceptance.');
      }
      Map<String, dynamic>? receipt;
      try {
        receipt = await widget.api.receipt(
          CollectorStyle.id(payment['paymentId'])!,
        );
      } catch (_) {
        // Payment is accepted even when receipt retrieval needs a retry.
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => PaymentSuccessScreen(
            token: widget.api.token,
            payment: payment,
            borrowerName: CollectorStyle.value(
              receipt?['borrowerName'],
              CollectorStyle.value(
                widget.loan['borrowerName'],
                'Borrower details unavailable',
              ),
            ),
            receipt: receipt,
            previewMode: false,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(
        () => error =
            '$e\n\nThe outcome may be uncertain. Do not create a new payment. '
            'Retry with the SAME transaction ID or check with the manager.',
      );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locked = busy || attempted != null;
    final outstanding = num.tryParse(
      '${widget.loan['outstandingBalance'] ?? ''}',
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Record cash payment')),
      body: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.all(17),
          children: [
            CollectorStyle.heading(
              'Confirm collection',
              'Select an assigned borrower — no manual loan IDs',
            ),
            const SizedBox(height: 13),
            CollectorStyle.card(
              child: Column(
                children: [
                  CollectorStyle.row('Borrower', widget.loan['borrowerName']),
                  CollectorStyle.row('Loan code', widget.loan['loanCode']),
                  CollectorStyle.row(
                    'Outstanding',
                    CollectorStyle.money(widget.loan['outstandingBalance']),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 13),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: dueItems,
              builder: (context, snap) {
                if (!snap.hasData) return const SizedBox.shrink();
                final loanId = CollectorStyle.id(widget.loan['loanId']);
                final sum = snap.data!
                    .where((e) => CollectorStyle.id(e['loanId']) == loanId)
                    .fold<double>(
                      0,
                      (total, e) =>
                          total +
                          (double.tryParse('${e['remainingAmount']}') ?? 0),
                    );
                if (sum <= 0) return const SizedBox.shrink();
                return CollectorStyle.card(
                  child: Column(
                    children: [
                      CollectorStyle.row(
                        'Total currently due (incl. overdue)',
                        CollectorStyle.money(sum),
                      ),
                      OutlinedButton.icon(
                        onPressed: locked
                            ? null
                            : () => setState(() {
                                type = 'Full';
                                amount.text = sum.toStringAsFixed(2);
                              }),
                        icon: const Icon(Icons.edit_note_outlined),
                        label: const Text('Use total due now'),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 13),
            Wrap(
              spacing: 9,
              children: [
                for (final value in const ['Full', 'Partial'])
                  ChoiceChip(
                    label: Text(value),
                    selected: type == value,
                    onSelected: locked
                        ? null
                        : (_) => setState(() => type = value),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: amount,
              enabled: !locked,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Amount received (LKR)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              validator: (v) {
                final input = (v ?? '').trim();
                if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(input)) {
                  return 'Enter a valid amount with max 2 decimals';
                }
                final parsed = double.tryParse(input);
                if (parsed == null || !parsed.isFinite || parsed <= 0) {
                  return 'Enter an amount greater than zero';
                }
                if (outstanding != null && parsed > outstanding) {
                  return 'Amount exceeds outstanding loan balance';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            const Text(
              'Full means paying the remaining scheduled amount; '
              'enter the exact cash received. The backend validates the amount.',
              style: TextStyle(color: CollectorStyle.muted),
            ),
            if (attempted != null)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(
                  'An earlier attempt may have reached the server. '
                  'Amount and loan are locked to prevent duplicate submissions.',
                  style: TextStyle(color: Colors.deepOrange),
                ),
              ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: CollectorStyle.error(error, () => send()),
              ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: busy ? null : review,
              icon: Icon(
                attempted == null ? Icons.fact_check_outlined : Icons.refresh,
              ),
              label: Text(
                busy
                    ? 'Submitting...'
                    : attempted == null
                    ? 'Review payment'
                    : 'Retry same payment',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
