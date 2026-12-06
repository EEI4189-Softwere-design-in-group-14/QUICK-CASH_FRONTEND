import 'package:flutter/material.dart';
import 'borrower_api.dart';
import 'borrower_widgets.dart';

/// Read only from the signed-in borrower's authenticated loan-terms API.
/// Never infer a payable total from a percentage and never accept ambiguous terms.
class BorrowerTermsPage extends StatefulWidget {
  final BorrowerApi api;
  final Map<String, dynamic> loan;
  const BorrowerTermsPage({super.key, required this.api, required this.loan});
  @override
  State<BorrowerTermsPage> createState() => _BorrowerTermsPageState();
}

class _BorrowerTermsPageState extends State<BorrowerTermsPage> {
  bool reviewed = false;
  bool busy = false;
  final declineReason = TextEditingController();
  late Future<Map<String, dynamic>> termsFuture;

  @override
  void initState() {
    super.initState();
    _refresh();
  }
  void _refresh() {
    final id = borrowerLoanId(widget.loan);
    termsFuture = id == null
        ? Future<Map<String, dynamic>>.error('Loan ID is missing')
        : widget.api.loanTerms(id);
  }

  @override
  void dispose() { declineReason.dispose(); super.dispose(); }

  bool _unambiguous(Map<String, dynamic> t) {
    if ('${t['loanStatus']}' != 'APPROVED' ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch('${t['termsHash'] ?? ''}')) return false;
    final approved = num.tryParse('${t['approvedAmount']}');
    final total = num.tryParse('${t['totalRepaymentAmount']}');
    final rate = num.tryParse('${t['interestRate']}');
    if (approved == null || approved <= 0 || total == null || total < approved || rate == null) return false;
    if ('${t['repaymentPlanType']}' == 'DAILY_FIXED_TOTAL') {
      final days = int.tryParse('${t['repaymentDays']}');
      final interest = num.tryParse('${t['interestAmount']}');
      return days != null && days > 0 && interest != null &&
          (total - approved - interest).abs() < 0.011;
    }
    if ('${t['repaymentPlanType']}' == 'MONTHLY_PRINCIPAL_ONLY') {
      final months = int.tryParse('${t['repaymentMonths']}');
      // This prototype's monthly schedule excludes interest even when a rate is set.
      // Do not record consent on contradictory financial disclosures.
      return months != null && months > 0 && rate == 0 && (total-approved).abs() < 0.011;
    }
    return false;
  }

  Future<void> _decide(Map<String, dynamic> t, String decision) async {
    if (busy) return;
    if (decision == 'ACCEPTED' && (!reviewed || !_unambiguous(t))) return;
    final reason = declineReason.text.trim();
    if (decision == 'DECLINED' && reason.length < 5) {
      borrowerMessage(context, 'Please enter a reason of at least 5 characters.');
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(decision == 'ACCEPTED' ? 'Accept final terms?' : 'Decline terms?'),
        content: Text(decision == 'ACCEPTED'
            ? 'This records your consent to the exact Manager-approved financial terms.'
            : 'This records a declined decision and sends the reason for review.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Back')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirm')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => busy = true);
    try {
      await widget.api.decideTerms(
        borrowerLoanId(widget.loan)!, decision, '${t['termsHash']}',
        reason: decision == 'DECLINED' ? reason : null,
      );
      if (!mounted) return;
      borrowerMessage(context, 'Your $decision decision was saved to the backend.');
      setState(() { _refresh(); reviewed = false; });
    } catch (e) {
      if (mounted) borrowerMessage(context, '$e');
    } finally { if (mounted) setState(() => busy = false); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Approved terms & consent'), actions: [
      IconButton(icon: const Icon(Icons.refresh), onPressed: busy ? null : () => setState(_refresh)),
    ]),
    body: SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      const BorrowerSection('Final terms review', subtitle: 'Fetched from the borrower-owned, Manager-approved loan record'),
      BorrowerAsync<Map<String,dynamic>>(future: termsFuture, builder: (t) {
        final safe = _unambiguous(t);
        final current = '${t['decision'] ?? 'UNKNOWN'}';
        final canAct = '${t['loanStatus']}' == 'APPROVED' &&
            current != 'ACCEPTED' && current != 'DECLINED';
        return Column(children: [
          BorrowerPanel(child: Column(children: [
            BorrowerDataRow('Loan code', borrowerLabel(t['loanCode'])),
            BorrowerDataRow('Status', borrowerLabel(t['loanStatus'])),
            BorrowerDataRow('Requested amount', borrowerMoney(t['requestedAmount'])),
            BorrowerDataRow('Approved amount', borrowerMoney(t['approvedAmount'])),
            BorrowerDataRow('Repayment plan', borrowerLabel(t['repaymentPlanType'])),
            BorrowerDataRow('Interest rate (%)', borrowerLabel(t['interestRate'])),
            BorrowerDataRow('Repayment months', borrowerLabel(t['repaymentMonths'])),
            if (t['repaymentDays'] != null)
              BorrowerDataRow('Repayment days', borrowerLabel(t['repaymentDays'])),
            BorrowerDataRow('Interest amount', borrowerMoney(t['interestAmount'])),
            BorrowerDataRow('Total repayment shown by API', borrowerMoney(t['totalRepaymentAmount'])),
            const Divider(),
            Text('${t['scheduleDisclosure'] ?? 'No repayment schedule disclosure'}'),
            const SizedBox(height: 6),
            BorrowerDataRow('Your recorded decision', borrowerLabel(current)),
          ])),
          const SizedBox(height: 10),
          if (!safe) const BorrowerPanel(child: Text(
            'Acceptance blocked: The approved amount, interest and repayment schedule are not fully reconciled. Ask the Manager to correct and disclose the final total before you consent.',
            style: TextStyle(color: Color(0xFF946000)),
          )),
          if (current == 'ACCEPTED' || current == 'DECLINED')
            const BorrowerPanel(child: Text('A decision is already saved. Contact the Manager for any further changes.')),
          CheckboxListTile(
            value: reviewed,
            onChanged: busy || !canAct ? null : (v) => setState(() => reviewed = v ?? false),
            title: const Text('I have reviewed the complete server-provided final terms.'),
          ),
          TextField(
            controller: declineReason,
            maxLines: 3, maxLength: 500,
            enabled: canAct && !busy,
            decoration: const InputDecoration(
              labelText: 'Reason to decline or request review (at least 5 characters)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: busy || !canAct || !reviewed || !safe ? null : () => _decide(t, 'ACCEPTED'),
            child: Text(busy ? 'Saving...' : 'Accept final loan terms'),
          ),
          const SizedBox(height: 7),
          OutlinedButton(
            onPressed: busy || !canAct ? null : () => _decide(t, 'DECLINED'),
            child: const Text('Decline and request review'),
          ),
        ]);
      }),
    ])),
  );
}
