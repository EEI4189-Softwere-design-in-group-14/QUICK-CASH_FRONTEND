import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../widgets/quickcash_manager_ui.dart';

String qcValue(Object? v, [String fallback = '—']) =>
    v == null || '$v'.trim().isEmpty ? fallback : '$v';

String qcMoney(Object? value) {
  final number = num.tryParse('${value ?? ''}');
  if (number == null) return 'LKR —';
  final parts = number.toStringAsFixed(2).split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return 'LKR $whole.${parts[1]}';
}

class QcDetailScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool demo;
  final List<Widget> children;
  const QcDetailScaffold({super.key, required this.title,
    this.subtitle = '', this.demo = false, required this.children});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: QcDesign.canvas,
    appBar: AppBar(
      backgroundColor: QcDesign.canvas,
      foregroundColor: QcDesign.ink,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
      children: [
        QcDesign.heading(title, subtitle: subtitle.isEmpty ? null : subtitle),
        const SizedBox(height: 14),
        if (demo) const QcDemoNotice(),
        ...children,
      ],
    ),
  );
}

class QcDemoNotice extends StatelessWidget {
  const QcDemoNotice({super.key});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF5DF),
      borderRadius: BorderRadius.circular(11),
      border: Border.all(color: const Color(0xFFEBCF8C)),
    ),
    child: const Row(children: [
      Icon(Icons.visibility_outlined, color: Color(0xFF996200), size: 18),
      SizedBox(width: 8),
      Expanded(child: Text('DESIGN PREVIEW · Example data only. Nothing is saved to MySQL.',
        style: TextStyle(color: Color(0xFF76520B), fontSize: 11, fontWeight: FontWeight.w700))),
    ]),
  );
}

class QcSectionLabel extends StatelessWidget {
  final String text;
  const QcSectionLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 10),
    child: Text(text, style: const TextStyle(color: QcDesign.ink,
      fontSize: 17, fontWeight: FontWeight.w800)),
  );
}

class QcPrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  const QcPrimaryButton(this.label, {super.key, required this.icon, this.onPressed});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: QcDesign.green,
        padding: const EdgeInsets.symmetric(vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
    ),
  );
}

class QcSmallStatus extends StatelessWidget {
  final String status;
  const QcSmallStatus(this.status, {super.key});
  @override
  Widget build(BuildContext context) {
    final upper = status.toUpperCase();
    final color = upper.contains('OVERDUE') || upper.contains('REJECT') || upper.contains('MISSING')
        ? const Color(0xFFAB3B3B)
        : upper.contains('PENDING') || upper.contains('SHORT') || upper.contains('DUE')
            ? const Color(0xFF9D6800)
            : QcDesign.green;
    return QcDesign.badge(status, color: color);
  }
}

class ManagerKycDesignPage extends StatelessWidget {
  final Map<String, dynamic> borrower;
  final bool demo;
  final VoidCallback? onOpenApproval;
  const ManagerKycDesignPage({super.key, required this.borrower,
    required this.demo, this.onOpenApproval});

  @override
  Widget build(BuildContext context) {
    final fields = <(String, IconData, bool)>[
      ('NIC front', Icons.badge_outlined, true),
      ('NIC back', Icons.badge_outlined, true),
      ('Address proof', Icons.home_outlined, true),
      ('Selfie photo', Icons.photo_camera_outlined, false),
    ];
    final name = qcValue(borrower['fullName'], 'Borrower');
    return QcDetailScaffold(
      title: 'KYC review', subtitle: 'Verify documents and eligibility', demo: demo,
      children: [
        QcDesign.card(child: Column(children: [
          Row(children: [
            CircleAvatar(backgroundColor: QcDesign.mint,
              child: Text(name.isEmpty ? 'B' : name[0].toUpperCase(),
                style: const TextStyle(color: QcDesign.green, fontWeight: FontWeight.w800))),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              Text(qcValue(borrower['borrowerCode']),
                style: const TextStyle(color: QcDesign.grey)),
            ])),
            QcSmallStatus(qcValue(borrower['status'], 'PENDING')),
          ]),
        ])),
        const QcSectionLabel('Documents'),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: fields.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10,
            childAspectRatio: 1.30),
          itemBuilder: (context, index) {
            final field = fields[index];
            return QcDesign.card(padding: const EdgeInsets.all(11), child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Container(
                  alignment: Alignment.center,
                  width: double.infinity,
                  decoration: BoxDecoration(color: QcDesign.mint,
                    borderRadius: BorderRadius.circular(9)),
                  child: Icon(field.$2, color: QcDesign.green, size: 28),
                )),
                const SizedBox(height: 7),
                Text(field.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                const SizedBox(height: 2),
                Text(demo ? (field.$3 ? 'Example: Uploaded' : 'Example: Missing') : 'Verification unavailable',
                  style: TextStyle(fontSize: 11, color: demo && field.$3
                    ? QcDesign.green : QcDesign.grey)),
              ],
            ));
          },
        ),
        const QcSectionLabel('Personal details'),
        QcDesign.card(child: Column(children: [
          QcDesign.labeledValue('Full name', borrower['fullName']),
          QcDesign.labeledValue('Address', borrower['address']),
          QcDesign.labeledValue('Mobile', borrower['phone']),
          QcDesign.labeledValue('NIC', borrower['nic']),
        ])),
        const QcSectionLabel('Guarantor'),
        QcDesign.card(child: Column(children: [
          QcDesign.labeledValue('Name', demo ? 'Mahesh Perera' : null),
          QcDesign.labeledValue('Relationship', demo ? 'Spouse' : null),
          QcDesign.labeledValue('NIC', demo ? 'Ending 3342' : null),
        ])),
        const QcSectionLabel('Eligibility checks'),
        QcDesign.card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final s in ['NIC matches records', 'No active loan on record',
                           'Guarantor details provided', 'Selfie photo required'])
            Padding(padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(children: [
                Icon(demo && s == 'Selfie photo required'
                  ? Icons.error_outline : Icons.help_outline,
                  color: demo && s == 'Selfie photo required'
                    ? const Color(0xFFB77B00) : QcDesign.grey, size: 17),
                const SizedBox(width: 8),
                Expanded(child: Text(s, style: const TextStyle(fontSize: 13))),
              ])),
        ])),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Document request needs backend integration. Nothing was sent.'))),
          icon: const Icon(Icons.request_page_outlined),
          label: const Text('Request missing document (UI only)'),
        ),
        const SizedBox(height: 8),
        QcPrimaryButton(demo ? 'Approval preview only' : 'Open borrower approval',
          icon: Icons.verified_outlined,
          onPressed: demo ? () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Demo only. No borrower status changed.')))
            : onOpenApproval),
      ],
    );
  }
}

class ManagerLoanApplicationDesignPage extends StatelessWidget {
  final Map<String, dynamic> loan;
  final bool demo;
  final VoidCallback? onOpenApproval;
  const ManagerLoanApplicationDesignPage({super.key, required this.loan,
    required this.demo, this.onOpenApproval});

  @override
  Widget build(BuildContext context) => QcDetailScaffold(
    title: 'Review application', subtitle: 'Approve or reject', demo: demo,
    children: [
      QcDesign.card(child: Column(children: [
        Row(children: [
          Expanded(child: Text(qcValue(loan['borrowerName'],
            qcValue(loan['borrowerCode'], 'Borrower')),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
          QcSmallStatus(qcValue(loan['status'], 'PENDING')),
        ]),
        const SizedBox(height: 12),
        QcDesign.labeledValue('Loan code', loan['loanCode']),
        QcDesign.labeledValue('Amount requested', qcMoney(loan['requestedAmount'])),
        QcDesign.labeledValue('Repayment', 'Daily collection'),
        QcDesign.labeledValue('Term', demo ? '60 days' :
          '${qcValue(loan['repaymentMonths'])} months'),
        QcDesign.labeledValue('Purpose', loan['purpose']),
        QcDesign.labeledValue('Guarantor', loan['guarantorFullName']),
      ])),
      const QcSectionLabel('Checks before approval'),
      QcDesign.card(child: Column(children: [
        for (final check in [
          'KYC verified', 'Guarantor provided',
          'No active or overdue loans', 'Within lending limit',
        ])
          Padding(padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(children: [
              const Icon(Icons.fact_check_outlined, color: QcDesign.grey, size: 18),
              const SizedBox(width: 9),
              Expanded(child: Text(check)),
              const Text('Check', style: TextStyle(color: QcDesign.grey, fontSize: 12)),
            ])),
      ])),
      const SizedBox(height: 13),
      OutlinedButton.icon(
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('KYC-document endpoint is not connected.'))),
        icon: const Icon(Icons.description_outlined),
        label: const Text('View KYC documents (not connected)'),
      ),
      const SizedBox(height: 9),
      Row(children: [
        Expanded(child: OutlinedButton.icon(
          onPressed: demo ? () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Demo: rejection not saved.')))
            : onOpenApproval,
          icon: const Icon(Icons.close), label: const Text('Reject'))),
        const SizedBox(width: 10),
        Expanded(child: FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: QcDesign.green),
          onPressed: demo ? () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Demo: approval not saved.')))
            : onOpenApproval,
          icon: const Icon(Icons.check), label: const Text('Approve loan'))),
      ]),
      const SizedBox(height: 8),
      Text(demo ? 'Preview only — approval does not change the database.' :
        'Real approval or rejection is completed in the existing manager review flow.',
        textAlign: TextAlign.center,
        style: const TextStyle(color: QcDesign.grey, fontSize: 12)),
    ],
  );
}

class ManagerLoanDetailsDesignPage extends StatelessWidget {
  final Map<String, dynamic> loan;
  final bool demo;
  final VoidCallback? onOpenReview;
  const ManagerLoanDetailsDesignPage({super.key, required this.loan,
    required this.demo, this.onOpenReview});
  @override
  Widget build(BuildContext context) => QcDetailScaffold(
    title: 'Loan details', subtitle: qcValue(loan['loanCode']), demo: demo,
    children: [
      Container(padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white,
          borderRadius: BorderRadius.circular(16), border: Border.all(color: QcDesign.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Text('Outstanding balance', style: TextStyle(color: QcDesign.grey)),
            const Spacer(), QcSmallStatus(qcValue(loan['status'], 'UNKNOWN')),
          ]),
          const SizedBox(height: 8),
          Text(qcMoney(loan['outstandingBalance'] ?? loan['approvedAmount']),
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: QcDesign.green)),
          const SizedBox(height: 7),
          Text('Loan ${qcMoney(loan['approvedAmount'] ?? loan['requestedAmount'])}',
            style: const TextStyle(color: QcDesign.grey)),
        ])),
      const QcSectionLabel('Loan terms'),
      QcDesign.card(child: Column(children: [
        QcDesign.labeledValue('Borrower', loan['borrowerName'] ?? loan['borrowerCode']),
        QcDesign.labeledValue('Loan code', loan['loanCode']),
        QcDesign.labeledValue('Status', loan['status']),
        QcDesign.labeledValue('Term', demo ? '50 days' : '${qcValue(loan['repaymentMonths'])} months'),
        QcDesign.labeledValue('Interest rate', loan['interestRate']),
        QcDesign.labeledValue('Assigned collector', loan['assignedCollectorName'] ?? loan['demoCollector']),
      ])),
      const QcSectionLabel('Penalty'),
      QcDesign.card(child: Row(children: [
        const Icon(Icons.warning_amber_outlined, color: Color(0xFFA94F40)),
        const SizedBox(width: 9),
        Expanded(child: Text(demo
          ? '${qcMoney(loan['demoPenalty'])} example late charge'
          : 'Penalty details need a verified backend API.')),
      ])),
      const QcSectionLabel('Repayment schedule'),
      QcDesign.card(child: demo ? Column(children: [
        for (final (date, state) in [
          ('30 Nov', 'Missed'), ('1 Dec', 'Missed'), ('2 Dec', 'Missed'),
          ('3 Dec', 'Due today'), ('4 Dec', 'Upcoming')])
          Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(children: [
            Expanded(child: Text(date)),
            const Text('LKR 200', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(width: 12),
            QcSmallStatus(state),
          ])),
        const SizedBox(height: 8),
        const Text('Example repayment schedule only', style: TextStyle(color: QcDesign.grey, fontSize: 11)),
      ]) : const Text('Manager repayment schedule is not yet connected to the live API.',
        style: TextStyle(color: QcDesign.grey))),
      const QcSectionLabel('Guarantor'),
      QcDesign.card(child: Column(children: [
        QcDesign.labeledValue('Name', loan['guarantorFullName']),
        QcDesign.labeledValue('NIC', loan['guarantorNic']),
        QcDesign.labeledValue('Phone', loan['guarantorPhone']),
      ])),
      const SizedBox(height: 12),
      if (onOpenReview != null) QcPrimaryButton('Open approval workflow',
        icon: Icons.fact_check_outlined, onPressed: onOpenReview),
    ],
  );
}

class ManagerBorrowerProfileDesignPage extends StatelessWidget {
  final Map<String, dynamic> borrower;
  final List<Map<String, dynamic>> loans;
  final List<Map<String, dynamic>> payments;
  final bool demo;
  final void Function(Map<String, dynamic>)? onLoanTap;
  const ManagerBorrowerProfileDesignPage({super.key, required this.borrower,
    required this.loans, required this.payments, required this.demo, this.onLoanTap});

  @override
  Widget build(BuildContext context) {
    final borrowerId = borrower['borrowerId'] ?? borrower['id'];
    final borrowerCode = borrower['borrowerCode'];
    final ownLoans = loans.where((loan) =>
      (borrowerId != null && '${loan['borrowerId']}' == '$borrowerId') ||
      (borrowerCode != null && '${loan['borrowerCode']}' == '$borrowerCode')).toList();
    final loanIds = ownLoans.map((loan) => '${loan['loanId'] ?? loan['id']}').toSet();
    final paymentRows = payments.where((p) => loanIds.contains('${p['loanId']}')).toList();
    final active = ownLoans.where((loan) => '${loan['status']}'.toUpperCase() == 'ACTIVE').toList();
    final name = qcValue(borrower['fullName'], 'Borrower');
    return QcDetailScaffold(
      title: 'Borrower profile', subtitle: name, demo: demo,
      children: [
        QcDesign.card(child: Column(children: [
          Row(children: [
            CircleAvatar(backgroundColor: QcDesign.mint,
              child: Text(name[0].toUpperCase(), style: const TextStyle(color: QcDesign.green))),
            const SizedBox(width: 10),
            Expanded(child: Text(name,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17))),
            QcSmallStatus(qcValue(borrower['demoState'] ?? borrower['status'])),
          ]),
          const SizedBox(height: 8),
          QcDesign.labeledValue('NIC', borrower['nic']),
          QcDesign.labeledValue('Address', borrower['address']),
          QcDesign.labeledValue('Phone', borrower['phone']),
          QcDesign.labeledValue('Assigned collector', borrower['demoCollector']),
          QcDesign.labeledValue('Next payment', borrower['demoNextDue']),
        ])),
        const QcSectionLabel('Active loan'),
        if (active.isEmpty) QcDesign.card(child: const Text('No active loan found in the current data.')),
        for (final loan in active) Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: QcDesign.card(child: Column(children: [
            QcDesign.labeledValue('Loan', loan['loanCode']),
            QcDesign.labeledValue('Outstanding', qcMoney(loan['outstandingBalance'])),
            const SizedBox(height: 8),
            QcPrimaryButton('View loan details', icon: Icons.receipt_long_outlined,
              onPressed: () => onLoanTap?.call(loan)),
          ])),
        ),
        const QcSectionLabel('Payment history'),
        if (paymentRows.isEmpty) QcDesign.card(child: const Text('No linked payment records available.')),
        for (final payment in paymentRows.take(6))
          Padding(padding: const EdgeInsets.only(bottom: 7),
            child: QcDesign.card(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
              child: Row(children: [
                Expanded(child: Text(qcValue(payment['paymentDate']).split('T').first,
                  style: const TextStyle(fontWeight: FontWeight.w700))),
                Text(qcMoney(payment['amount']),
                  style: const TextStyle(fontWeight: FontWeight.w700, color: QcDesign.green)),
                const SizedBox(width: 8),
                const QcSmallStatus('Paid'),
              ]))),
        const QcSectionLabel('KYC documents'),
        QcDesign.card(child: Row(children: [
          const Icon(Icons.description_outlined, color: QcDesign.green),
          const SizedBox(width: 10),
          Expanded(child: Text(demo ? 'Example: verified on 21 Nov' :
            'KYC document records are not exposed by the current API.')),
        ])),
      ],
    );
  }
}

class ManagerPenaltiesDesignPage extends StatefulWidget {
  final bool demo;
  const ManagerPenaltiesDesignPage({super.key, required this.demo});
  @override
  State<ManagerPenaltiesDesignPage> createState() => _ManagerPenaltiesDesignPageState();
}

class _ManagerPenaltiesDesignPageState extends State<ManagerPenaltiesDesignPage> {
  final Map<String, String> _previewDecisions = {};

  void _previewDecision(String loan, String decision) {
    if (!widget.demo) return;
    setState(() => _previewDecisions[loan] = decision);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:
      Text('Preview only: $decision selected. No penalty was saved.')));
  }

  @override
  Widget build(BuildContext context) => QcDetailScaffold(
    title: 'Manage penalties', subtitle: 'Late payment charges', demo: widget.demo,
    children: [
      QcDesign.card(child: const Row(children: [
        Icon(Icons.info_outline, color: QcDesign.green),
        SizedBox(width: 9),
        Expanded(child: Text('Penalty rates are configured by the Admin. Manager actions require secured backend endpoints.',
          style: TextStyle(fontSize: 12))),
      ])),
      const QcSectionLabel('Late installments'),
      if (!widget.demo)
        QcDesign.card(child: const Column(children: [
          Icon(Icons.integration_instructions_outlined, size: 38, color: QcDesign.green),
          SizedBox(height: 10),
          Text('No live penalty API is connected yet.'),
          SizedBox(height: 5),
          Text('Use the app menu → Show sample design to preview this screen.',
            textAlign: TextAlign.center, style: TextStyle(color: QcDesign.grey)),
        ])),
      if (widget.demo)
        for (final item in [
          ('Dilani Jayasuriya', '3 days late', 10000, 150, 'DEMO-L01'),
          ('Rohan Wickramasinghe', '1 day late', 20000, 50, 'DEMO-L02'),
        ])
          Padding(padding: const EdgeInsets.only(bottom: 12),
            child: QcDesign.card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(item.$1,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                QcSmallStatus(item.$2),
              ]),
              const SizedBox(height: 5),
              Text('Loan ${qcMoney(item.$3)}', style: const TextStyle(color: QcDesign.grey)),
              const SizedBox(height: 10),
              QcDesign.labeledValue('Late payment charge', qcMoney(item.$4)),
              if (_previewDecisions.containsKey(item.$5))
                QcSmallStatus('Preview: ${_previewDecisions[item.$5]}'),
              const SizedBox(height: 9),
              Row(children: [
                Expanded(child: OutlinedButton(onPressed: () => _previewDecision(item.$5, 'Waived'),
                  child: const Text('Waive'))),
                const SizedBox(width: 8),
                Expanded(child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: QcDesign.green),
                  onPressed: () => _previewDecision(item.$5, 'Applied'),
                  child: const Text('Apply penalty'))),
              ]),
            ]))),
    ],
  );
}

class ManagerOtpDesignPage extends StatefulWidget {
  final bool demo;
  final VoidCallback onOpenLiveOtp;
  const ManagerOtpDesignPage({super.key, required this.demo,
    required this.onOpenLiveOtp});
  @override
  State<ManagerOtpDesignPage> createState() => _ManagerOtpDesignPageState();
}

class _ManagerOtpDesignPageState extends State<ManagerOtpDesignPage> {
  final _otp = TextEditingController();
  @override
  void dispose() { _otp.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => QcDetailScaffold(
    title: 'Disburse loan', subtitle: 'OTP verification required', demo: widget.demo,
    children: [
      QcDesign.card(child: const Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(children: [Icon(Icons.check_circle, color: QcDesign.green), Text('Review')]),
          Column(children: [Icon(Icons.looks_two_outlined, color: QcDesign.green), Text('Verify OTP')]),
          Column(children: [Icon(Icons.receipt_outlined, color: QcDesign.grey), Text('Receipt')]),
        ])),
      QcDesign.gap,
      QcDesign.card(child: Column(children: [
        QcDesign.labeledValue('Disbursing to', widget.demo ? 'Sanduni Silva' : 'Select approved loan in live workflow'),
        if (widget.demo) QcDesign.labeledValue('Amount', qcMoney(20000)),
        QcDesign.labeledValue('Approved by', widget.demo ? 'QuickCash Test Manager' : 'Verified manager'),
      ])),
      const QcSectionLabel('Enter the 6-digit code'),
      QcDesign.card(child: Column(children: [
        const Text('Sent to your registered mobile number',
          style: TextStyle(color: QcDesign.grey)),
        const SizedBox(height: 14),
        TextField(controller: _otp, maxLength: 6, keyboardType: TextInputType.number,
          obscureText: true,
          decoration: InputDecoration(
            hintText: '●  ●  ●  ●  ●  ●',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            helperText: widget.demo ? 'Design preview. Any code is not verified.' :
              'Use the live OTP flow below for actual transactions.',
          )),
        const SizedBox(height: 8),
        TextButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Resend is available in the real OTP screen.'))),
          child: const Text('Resend code')),
      ])),
      const SizedBox(height: 12),
      QcPrimaryButton(widget.demo ? 'Confirm and disburse (preview)' : 'Open live OTP disbursement',
        icon: Icons.lock_open_outlined,
        onPressed: widget.demo ? () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Design preview only. No OTP was verified and no money was disbursed.')))
        : widget.onOpenLiveOtp),
      const SizedBox(height: 11),
      const Text('For actual loan disbursement, always use the existing verified API flow.',
        textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: QcDesign.grey)),
    ],
  );
}

class ManagerReconciliationDesignPage extends StatefulWidget {
  final String token;
  final bool demo;
  final VoidCallback onOpenLiveReconciliation;
  const ManagerReconciliationDesignPage({super.key, required this.token,
    required this.demo, required this.onOpenLiveReconciliation});
  @override
  State<ManagerReconciliationDesignPage> createState() => _ManagerReconciliationDesignPageState();
}

class _ManagerReconciliationDesignPageState extends State<ManagerReconciliationDesignPage> {
  late Future<num?> _systemAmount;
  bool _flagged = false;
  @override
  void initState() { super.initState(); _reload(); }
  void _reload() {
    if (widget.demo) { _systemAmount = Future.value(1300); return; }
    _systemAmount = _readAmount();
  }
  Future<num?> _readAmount() async {
    final api = ApiClient();
    try {
      final date = DateTime.now().toIso8601String().split('T').first;
      final result = await api.request('GET',
        '/manager/reconciliations/preview?date=$date', token: widget.token);
      return result is Map ? num.tryParse('${result['systemCollectionTotal']}') : null;
    } finally { api.close(); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: QcDesign.canvas,
    appBar: AppBar(title: const Text('Bank reconciliation'), backgroundColor: QcDesign.canvas),
    body: FutureBuilder<num?>(future: _systemAmount, builder: (context, snap) {
      final system = snap.data;
      return ListView(padding: const EdgeInsets.all(16), children: [
        QcDesign.heading('Bank reconciliation', subtitle: 'Payments vs bank deposits'),
        const SizedBox(height: 14),
        if (widget.demo) const QcDemoNotice(),
        QcDesign.card(child: Column(children: [
          QcDesign.labeledValue('Payments recorded', snap.connectionState == ConnectionState.done
            ? qcMoney(system) : 'Loading...'),
          QcDesign.labeledValue('Bank deposits', widget.demo ? qcMoney(1000) : 'Enter in live workflow'),
        ])),
        const SizedBox(height: 13),
        if (snap.hasError) QcDesign.card(child: Text('Could not load: ${snap.error}')),
        if (widget.demo) ...[
          Container(padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFFCE8E8),
              borderRadius: BorderRadius.circular(12)),
            child: const Text('1 difference to resolve: LKR 300 short',
              style: TextStyle(color: Color(0xFF9C3333), fontWeight: FontWeight.w700))),
          const QcSectionLabel('By collector'),
          for (final item in [
            ('Collector 1', 800, 800), ('Collector 2', 500, 200),
          ])
            Padding(padding: const EdgeInsets.only(bottom: 9),
              child: QcDesign.card(child: Column(children: [
                Row(children: [Expanded(child: Text(item.$1,
                  style: const TextStyle(fontWeight: FontWeight.bold))),
                  QcSmallStatus(item.$2 == item.$3 ? 'Matched' : 'Short LKR 300')]),
                const SizedBox(height: 7),
                QcDesign.labeledValue('Payments recorded', qcMoney(item.$2)),
                QcDesign.labeledValue('Bank deposit', qcMoney(item.$3)),
              ]))),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: () {
              setState(() => _flagged = !_flagged);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('Preview flag only. No server record created.')));
            }, icon: const Icon(Icons.flag_outlined),
              label: Text(_flagged ? 'Flagged (preview)' : 'Flag difference'))),
            const SizedBox(width: 8),
            Expanded(child: FilledButton.icon(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Preview only. No reconciliation saved.'))),
              icon: const Icon(Icons.check), label: const Text('Mark reconciled'))),
          ]),
        ] else ...[
          const QcSectionLabel('Record bank deposits'),
          QcDesign.card(child: const Text(
            'The live backend supplies overall collection totals. Collector-by-collector deposit comparisons are not yet available from this endpoint.',
            style: TextStyle(color: QcDesign.grey))),
          const SizedBox(height: 14),
          QcPrimaryButton('Open live bank reconciliation', icon: Icons.account_balance,
            onPressed: widget.onOpenLiveReconciliation),
        ],
      ]);
    }),
  );
}

class ManagerVerifyBorrowersDesignPage extends StatefulWidget {
  final Future<List<Map<String, dynamic>>> pending;
  final Future<List<Map<String, dynamic>>> all;
  final bool demo;
  final void Function(Map<String, dynamic>) onOpenKyc;
  final VoidCallback onOpenReview;
  const ManagerVerifyBorrowersDesignPage({super.key,
    required this.pending, required this.all, required this.demo,
    required this.onOpenKyc, required this.onOpenReview});
  @override
  State<ManagerVerifyBorrowersDesignPage> createState() =>
      _ManagerVerifyBorrowersDesignPageState();
}

class _ManagerVerifyBorrowersDesignPageState extends State<ManagerVerifyBorrowersDesignPage> {
  String _filter = 'Pending';
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: QcDesign.canvas,
    appBar: AppBar(title: const Text('Verify borrowers'), backgroundColor: QcDesign.canvas),
    body: FutureBuilder<List<List<Map<String, dynamic>>>>(
      future: Future.wait([widget.pending, widget.all]),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) return Center(child: Text('${snapshot.error}'));
        final pending = snapshot.data?[0] ?? [];
        final all = snapshot.data?[1] ?? [];
        final rows = _filter == 'Pending' ? pending : all.where((b) =>
          '${b['status']}'.toUpperCase().contains(_filter.toUpperCase())).toList();
        return ListView(padding: const EdgeInsets.all(16), children: [
          QcDesign.heading('Verify borrowers', subtitle: 'KYC and eligibility'),
          const SizedBox(height: 14),
          if (widget.demo) const QcDemoNotice(),
          Row(children: [
            for (final tab in ['Pending', 'Approved', 'Rejected'])
              Expanded(child: Padding(padding: const EdgeInsets.only(right: 5), child: ChoiceChip(
                label: Text(tab, style: const TextStyle(fontSize: 11)),
                selected: tab == _filter,
                selectedColor: QcDesign.mint,
                onSelected: (_) => setState(() => _filter = tab),
              ))),
          ]),
          const SizedBox(height: 11),
          if (rows.isEmpty) QcDesign.card(child: Text('No ${_filter.toLowerCase()} borrowers.')),
          for (final b in rows)
            Padding(padding: const EdgeInsets.only(bottom: 11),
              child: QcDesign.card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  CircleAvatar(backgroundColor: QcDesign.mint,
                    child: Text(qcValue(b['fullName'], 'B')[0],
                      style: const TextStyle(color: QcDesign.green))),
                  const SizedBox(width: 9),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(qcValue(b['fullName']),
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text('NIC ${qcValue(b['nic'])}',
                        style: const TextStyle(color: QcDesign.grey, fontSize: 12)),
                    ])),
                  QcSmallStatus(qcValue(b['status'])),
                ]),
                const QcSectionLabel('KYC checklist'),
                for (final checklist in ['NIC copy uploaded', 'Address proof uploaded',
                  'Guarantor details provided', 'Selfie photo uploaded'])
                  Padding(padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(children: [
                      Icon(widget.demo && checklist == 'Selfie photo uploaded'
                        ? Icons.cancel_outlined : Icons.help_outline,
                        color: QcDesign.grey, size: 17),
                      const SizedBox(width: 8),
                      Expanded(child: Text(checklist, style: const TextStyle(fontSize: 12))),
                      Text(widget.demo ? (checklist == 'Selfie photo uploaded'
                        ? 'Missing' : 'Sample') : 'Unknown',
                        style: const TextStyle(color: QcDesign.grey, fontSize: 11)),
                    ])),
                const SizedBox(height: 12),
                QcPrimaryButton('Review KYC documents', icon: Icons.description_outlined,
                  onPressed: () => widget.onOpenKyc(b)),
                if (_filter == 'Pending') ...[
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: OutlinedButton(onPressed: widget.demo
                      ? () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Preview only; borrower was not rejected.')))
                      : widget.onOpenReview, child: const Text('Reject'))),
                    const SizedBox(width: 9),
                    Expanded(child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: QcDesign.green),
                      onPressed: widget.demo
                        ? () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Preview only; borrower was not approved.')))
                        : widget.onOpenReview,
                      child: const Text('Approve'))),
                  ]),
                ],
              ]))),
        ]);
      },
    ),
  );
}

class ManagerOverdueDesignPage extends StatelessWidget {
  final bool demo;
  const ManagerOverdueDesignPage({super.key, required this.demo});
  @override
  Widget build(BuildContext context) => QcDetailScaffold(
    title: 'Overdue report', subtitle: 'Late installments by borrower', demo: demo,
    children: [
      if (!demo) QcDesign.card(child: const Column(children: [
        Icon(Icons.access_time_outlined, size: 38, color: QcDesign.green),
        SizedBox(height: 10),
        Text('Overdue portfolio endpoint not integrated.'),
        SizedBox(height: 6),
        Text('Use sample design mode to preview the layout. No overdue amount is invented.',
          textAlign: TextAlign.center, style: TextStyle(color: QcDesign.grey)),
      ])),
      if (demo) for (final (name, duration, amount) in [
        ('Dilani Jayasuriya', '3 days late', 150),
        ('Rohan Wickramasinghe', '1 day late', 50),
      ]) Padding(padding: const EdgeInsets.only(bottom: 10),
        child: QcDesign.card(child: Column(children: [
          Row(children: [Expanded(child: Text(name,
            style: const TextStyle(fontWeight: FontWeight.w800))),
            QcSmallStatus(duration)]),
          QcDesign.labeledValue('Example late charge', qcMoney(amount)),
        ]))),
    ],
  );
}
