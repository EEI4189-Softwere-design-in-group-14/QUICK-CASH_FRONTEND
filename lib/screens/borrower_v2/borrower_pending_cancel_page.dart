import 'package:flutter/material.dart';
import 'borrower_api.dart';
import 'borrower_widgets.dart';

class BorrowerPendingCancelPage extends StatefulWidget {
  final BorrowerApi api;
  final Map<String, dynamic> loan;
  const BorrowerPendingCancelPage({super.key, required this.api, required this.loan});
  @override State<BorrowerPendingCancelPage> createState() => _BorrowerPendingCancelPageState();
}
class _BorrowerPendingCancelPageState extends State<BorrowerPendingCancelPage> {
  final reason = TextEditingController();
  bool confirmCancellation = false;
  bool busy = false;
  @override void dispose() { reason.dispose(); super.dispose(); }
  Future<void> _submit() async {
    final loanId = borrowerLoanId(widget.loan);
    if (busy || loanId == null || !confirmCancellation || reason.text.trim().length < 5 ||
        '${widget.loan['status']}'.toUpperCase() != 'PENDING') {
      borrowerMessage(context, 'Confirm a PENDING loan and enter a reason (5+ characters).'); return;
    }
    final sure = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Cancel this loan request?'),
      content: Text('This will cancel ${borrowerLabel(widget.loan['loanCode'])}. It cannot be undone.'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Back')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirm cancellation'))],
    ));
    if (sure != true || !mounted) return;
    setState(() => busy = true);
    try {
      await widget.api.cancelLoan(loanId, reason.text.trim());
      if (!mounted) return;
      borrowerMessage(context, 'Pending loan application cancelled on the server.');
      Navigator.pop(context);
    } catch (e) { if (mounted) borrowerMessage(context, '$e'); }
    finally { if (mounted) setState(() => busy = false); }
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cancel pending request')),
    body: ListView(padding: const EdgeInsets.all(17), children: [
      const BorrowerSection('Pending request cancellation', subtitle: 'Only an unapproved PENDING application can be cancelled'),
      BorrowerPanel(child: Column(children: [
        BorrowerDataRow('Loan code', borrowerLabel(widget.loan['loanCode'])),
        BorrowerDataRow('Status', borrowerLabel(widget.loan['status'])),
        BorrowerDataRow('Requested amount', borrowerMoney(widget.loan['requestedAmount'])),
      ])),
      const SizedBox(height: 12),
      TextField(controller: reason, maxLines: 3, maxLength: 500,
        decoration: const InputDecoration(labelText: 'Reason for cancellation (at least 5 characters)', border: OutlineInputBorder())),
      CheckboxListTile(value: confirmCancellation, contentPadding: EdgeInsets.zero,
        onChanged: busy ? null : (v) => setState(() => confirmCancellation = v ?? false),
        title: const Text('I understand this cancels my PENDING application on the server.')),
      const SizedBox(height: 12),
      FilledButton(onPressed: busy ? null : _submit, child: Text(busy ? 'Cancelling...' : 'Submit cancellation')),
      TextButton(onPressed: busy ? null : () => Navigator.pop(context), child: const Text('Return to my loans')),
    ]),
  );
}
