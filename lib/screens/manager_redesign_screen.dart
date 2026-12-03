import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../widgets/quickcash_manager_ui.dart';
import 'loan_disbursement_screen.dart';
import 'login_screen.dart';
import 'manager_reconciliation_screen.dart';
import 'manager_reports_screen.dart';
import 'manager_review_screen.dart';
import 'manager_demo_data.dart';
import 'manager_design_details.dart';

/// Redesigned MANAGER / OWNER home. Uses live API results only.
/// It deliberately does not contain the sample borrower/financial figures in
/// the design reference: those examples are not real project data.
class ManagerRedesignScreen extends StatefulWidget {
  final UserSession session;
  const ManagerRedesignScreen({super.key, required this.session});

  @override
  State<ManagerRedesignScreen> createState() => _ManagerRedesignScreenState();
}

class _ManagerRedesignScreenState extends State<ManagerRedesignScreen> {
  int _tab = 0;
  late Future<Map<String, dynamic>> _dashboard;
  late Future<List<Map<String, dynamic>>> _borrowers;
  late Future<List<Map<String, dynamic>>> _activeLoans;
  late Future<List<Map<String, dynamic>>> _pendingBorrowers;
  late Future<List<Map<String, dynamic>>> _pendingLoans;
  late Future<List<Map<String, dynamic>>> _payments;
  String _search = '';
  String _borrowerFilter = 'All';
  bool _demo = false;
  final Set<String> _demoSelections = {'DEMO-L01', 'DEMO-L02'};
  String _demoCollector = 'Collector 1';

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<dynamic> _request(String method, String path, {Map<String, dynamic>? body}) async {
    final api = ApiClient();
    try {
      return await api.request(method, path, token: widget.session.token, body: body);
    } finally {
      api.close();
    }
  }

  Future<Map<String, dynamic>> _getMap(String path) async {
    final data = await _request('GET', path);
    if (data is Map) return Map<String, dynamic>.from(data);
    throw const ApiException('Unexpected dashboard response');
  }

  Future<List<Map<String, dynamic>>> _getList(String path) async {
    final data = await _request('GET', path);
    if (data is List) {
      return data.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    }
    throw const ApiException('Unexpected list response');
  }

  void _reload() {
    if (_demo) {
      _dashboard = Future.value(Map<String, dynamic>.from(ManagerDemoData.dashboard));
      _borrowers = Future.value(ManagerDemoData.borrowers.map((e) => Map<String, dynamic>.from(e)).toList());
      _activeLoans = Future.value(ManagerDemoData.loans
          .where((e) => e['status'] == 'ACTIVE').map((e) => Map<String, dynamic>.from(e)).toList());
      _pendingBorrowers = Future.value(ManagerDemoData.borrowers
          .where((e) => e['status'] == 'PENDING').map((e) => Map<String, dynamic>.from(e)).toList());
      _pendingLoans = Future.value(ManagerDemoData.loans
          .where((e) => e['status'] == 'PENDING').map((e) => Map<String, dynamic>.from(e)).toList());
      _payments = Future.value(ManagerDemoData.payments.map((e) => Map<String, dynamic>.from(e)).toList());
      return;
    }
    _dashboard = _getMap('/manager/dashboard');
    _borrowers = _getList('/manager/reports/borrowers');
    _activeLoans = _getList('/manager/reports/active-loans');
    _pendingBorrowers = _getList('/manager/borrowers/pending');
    _pendingLoans = _getList('/manager/loans/pending');
    _payments = _getList('/manager/reports/payments');
  }

  void _setDemo(bool value) {
    if (_demo == value) return;
    setState(() {
      _demo = value;
      _tab = 0;
      _search = '';
      _borrowerFilter = 'All';
      _reload();
    });
  }

  void _openBorrowerProfile(Map<String, dynamic> borrower) async {
    try {
      final loans = _demo
          ? ManagerDemoData.loans.map((e) => Map<String, dynamic>.from(e)).toList()
          : await _activeLoans;
      final payments = await _payments;
      if (!mounted) return;
      _open(ManagerBorrowerProfileDesignPage(
        borrower: borrower, loans: loans, payments: payments,
        demo: _demo,
        onLoanTap: (loan) => _open(ManagerLoanDetailsDesignPage(loan: loan, demo: _demo)),
      ));
    } catch (error) {
      if (mounted) _notice('Borrower profile could not be loaded: $error');
    }
  }

  void _openKyc(Map<String, dynamic> borrower) {
    _open(ManagerKycDesignPage(
      borrower: borrower, demo: _demo,
      onOpenApproval: () {
        if (_demo) { _notice('Sample preview only.'); return; }
        _review(ReviewType.borrowers);
      },
    ));
  }

  void _openLoanReview(Map<String, dynamic> loan) {
    _open(ManagerLoanApplicationDesignPage(
      loan: loan, demo: _demo,
      onOpenApproval: () {
        if (_demo) { _notice('Sample preview only.'); return; }
        _review(ReviewType.loans);
      },
    ));
  }

  void _openLoanDetails(Map<String, dynamic> loan) =>
      _open(ManagerLoanDetailsDesignPage(
        loan: loan, demo: _demo,
        onOpenReview: '${loan['status']}'.toUpperCase() == 'PENDING'
          ? () => _openLoanReview(loan) : null,
      ));

  void _openOtpDesign() => _open(ManagerOtpDesignPage(
    demo: _demo,
    onOpenLiveOtp: () {
      if (_demo) { _notice('Sample preview only.'); return; }
      Navigator.of(context).pop();
      _askLoanForDisbursement();
    },
  ));

  void _openReconciliationDesign() => _open(ManagerReconciliationDesignPage(
    token: widget.session.token, demo: _demo,
    onOpenLiveReconciliation: () => _open(ManagerReconciliationScreen(token: widget.session.token)),
  ));

  void _openPenalties() => _open(ManagerPenaltiesDesignPage(demo: _demo));

  Future<void> _refresh() async {
    setState(_reload);
    try { await _dashboard; } catch (_) { /* Error shown in FutureBuilder */ }
  }

  void _open(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    if (mounted) setState(_reload);
  }

  void _review(ReviewType type) {
    if (_demo) { _notice('Preview mode: approvals do not modify the database.'); return; }
    _open(ManagerReviewScreen(token: widget.session.token, type: type));
  }

  String _s(Map<String, dynamic> item, String key, [String fallback = '-']) {
    final v = item[key];
    return v == null || '$v'.trim().isEmpty ? fallback : '$v';
  }

  String _money(Object? amount) {
    final v = num.tryParse('${amount ?? ''}');
    if (v == null) return 'LKR -';
    final raw = v.toStringAsFixed(2).split('.');
    final number = raw[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
    return 'LKR $number.${raw[1]}';
  }

  Widget _load<T>(Future<T> future, Widget Function(T data) builder) => FutureBuilder<T>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Padding(padding: EdgeInsets.all(44), child: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasError) {
            return QcDesign.card(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Could not load data', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('${snapshot.error}', style: const TextStyle(color: QcDesign.grey)),
                TextButton.icon(onPressed: () => setState(_reload), icon: const Icon(Icons.refresh), label: const Text('Retry')),
              ],
            ));
          }
          return builder(snapshot.data as T);
        },
      );

  Widget _tile(String label, String subtitle, IconData icon, VoidCallback onTap, {bool enabled = true}) =>
      QcDesign.card(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: QcDesign.mint, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: QcDesign.green),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: QcDesign.ink)),
              const SizedBox(height: 3),
              Text(subtitle, style: const TextStyle(fontSize: 14, color: QcDesign.grey, fontWeight: FontWeight.w500)),
            ])),
            Icon(enabled ? Icons.chevron_right : Icons.lock_outline, color: QcDesign.grey),
          ]),
        ),
      );

  Widget _metric(String name, Object? value) => QcDesign.card(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: QcDesign.ink, fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 7),
            Text('${value ?? '-'}',
              style: const TextStyle(color: QcDesign.ink, fontWeight: FontWeight.w900, fontSize: 24)),
          ],
        ),
      );

  Widget _taskCard(String title, String subtitle, IconData icon, VoidCallback onTap) =>
      QcDesign.card(padding: const EdgeInsets.all(13), child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 42, height: 36,
            decoration: BoxDecoration(color: QcDesign.mint, borderRadius: BorderRadius.circular(9)),
            child: Icon(icon, color: QcDesign.green, size: 22)),
          const SizedBox(height: 9),
          Text(title, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: QcDesign.ink, fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(subtitle, maxLines: 3, overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: QcDesign.grey, fontSize: 14, fontWeight: FontWeight.w500)),
        ]),
      ));

  Widget _home() => _load(_dashboard, (data) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          QcDesign.heading('Hello, ${widget.session.name}', subtitle: '${widget.session.role} · ${widget.session.email}'),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: QcDesign.darkGreen, borderRadius: BorderRadius.circular(20)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Outstanding balance', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 5),
              Text(_money(data['totalOutstanding']),
                  style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
              const Divider(color: Colors.white30),
              Row(children: [
                Expanded(child: Text('Collected\n${_money(data['totalCollected'])}',
                    style: const TextStyle(color: Colors.white, fontSize: 14))),
                Expanded(child: Text('Disbursed\n${_money(data['totalDisbursed'])}',
                    style: const TextStyle(color: Colors.white, fontSize: 14))),
              ]),
            ]),
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2, childAspectRatio: 1.34, crossAxisSpacing: 10, mainAxisSpacing: 10,
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            children: [
              _metric('Borrowers', data['totalBorrowers']),
              _metric('Total loans', data['totalLoans']),
              _metric('Active loans', data['activeLoans']),
              _metric('Pending borrowers', data['pendingBorrowers']),
              _metric('Pending loans', data['pendingLoans']),
              _metric('Completed loans', data['completedLoans']),
            ],
          ),
          const SizedBox(height: 23),
          const Text('Manager tasks', style: TextStyle(color: QcDesign.ink, fontSize: 19, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2, childAspectRatio: 0.93,
            crossAxisSpacing: 11, mainAxisSpacing: 11,
            physics: const NeverScrollableScrollPhysics(), shrinkWrap: true,
            children: [
              _taskCard('Verify borrowers', 'KYC & eligibility', Icons.verified_user_outlined,
                () => _open(ManagerVerifyBorrowersDesignPage(
                  pending: _pendingBorrowers, all: _borrowers, demo: _demo,
                  onOpenKyc: _openKyc,
                  onOpenReview: () => _review(ReviewType.borrowers),
                ))),
              _taskCard('Approve loans', 'Approve or reject', Icons.fact_check_outlined, _loanReview),
              _taskCard('Disburse loan', 'OTP verified', Icons.lock_outline, _openOtpDesign),
              _taskCard('Assign borrowers', 'To field collectors', Icons.person_add_alt_1_outlined,
                () => setState(() => _tab = 3)),
              _taskCard('Reports', 'Loans, collections, overdue', Icons.bar_chart_outlined,
                () => setState(() => _tab = 4)),
              _taskCard('Bank reconciliation', 'Payments vs deposits', Icons.account_balance_outlined,
                _openReconciliationDesign),
            ],
          ),
          const SizedBox(height: 11),
          _tile('Manage penalties', 'Late payment charges', Icons.warning_amber_outlined,
            _openPenalties),
        ],
      ));

  void _loanReview() => _open(_ManagerListPage(
        title: 'Loan applications', subtitle: 'Pending applications',
        future: _pendingLoans, actionLabel: 'Review application',
        onAction: _openLoanReview,
        onDetails: _openLoanDetails,
      ));

  Future<void> _askLoanForDisbursement() async {
    if (_demo) { _notice('Preview only. No loan was disbursed.'); return; }
    final id = TextEditingController();
    final code = TextEditingController();
    final result = await showDialog<(int, String)>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Disburse approved loan'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Use an APPROVED loan ID and code from your actual database. The current main-branch API has no dedicated ready-to-disburse list endpoint.'),
          const SizedBox(height: 12),
          TextField(controller: id, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Loan ID')),
          TextField(controller: code, decoration: const InputDecoration(labelText: 'Loan code')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () {
            final loanId = int.tryParse(id.text.trim());
            if (loanId == null || loanId <= 0 || code.text.trim().isEmpty) return;
            Navigator.pop(ctx, (loanId, code.text.trim()));
          }, child: const Text('Continue')),
        ],
      ),
    );
    if (!mounted || result == null) return;
    _open(LoanDisbursementScreen(
      token: widget.session.token, loanId: result.$1, loanCode: result.$2));
  }

  Widget _borrowerDirectory() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        QcDesign.heading('Borrowers', subtitle: 'Search and manage borrower profiles'),
        const SizedBox(height: 14),
        TextField(
          onChanged: (value) => setState(() => _search = value.toLowerCase().trim()),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search), hintText: 'Search by name, code or NIC',
            filled: true, fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
          for (final value in ['All', 'Active', 'Overdue', 'Unassigned', 'Pending KYC'])
            Padding(padding: const EdgeInsets.only(right: 7), child: ChoiceChip(
              label: Text(value),
              selected: _borrowerFilter == value,
              selectedColor: QcDesign.mint,
              onSelected: (_) => setState(() => _borrowerFilter = value),
            )),
        ])),
        const SizedBox(height: 12),
        _load(_borrowers, (rows) {
          final matching = rows.where((b) {
            final searchMatch = b.values.any((v) =>
                '${v ?? ''}'.toLowerCase().contains(_search));
            if (!searchMatch) return false;
            final state = '${b['demoState'] ?? b['status']}'.toUpperCase();
            return switch (_borrowerFilter) {
              'Active' => state == 'ACTIVE' || state == 'APPROVED' || state == 'ON_TRACK',
              'Overdue' => state.contains('OVERDUE'),
              'Unassigned' => state.contains('UNASSIGNED'),
              'Pending KYC' => state.contains('PENDING'),
              _ => true,
            };
          }).toList();
          if (matching.isEmpty) {
            return _empty(_borrowerFilter == 'Overdue' || _borrowerFilter == 'Unassigned'
              ? 'No records for this filter. Live overdue/assignment categories need additional API data.'
              : 'No matching borrowers.');
          }
          return Column(children: matching.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: QcDesign.card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(backgroundColor: QcDesign.mint,
                  child: Text(_s(item,'fullName','B')[0], style: const TextStyle(color: QcDesign.green))),
                const SizedBox(width: 10),
                Expanded(child: Text(_s(item,'fullName','Borrower'),
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
                QcSmallStatus(_s(item, 'demoState', _s(item, 'status', 'Unknown'))),
              ]),
              const SizedBox(height: 9),
              Text('NIC ${_s(item,'nic')} · ${_s(item,'address')}',
                style: const TextStyle(color: QcDesign.grey, fontSize: 14)),
              if (_demo) ...[
                const SizedBox(height: 5),
                Text('Next payment: ${_s(item,'demoNextDue')}   ·   ${_s(item,'demoCollector')}',
                  style: const TextStyle(color: QcDesign.grey, fontSize: 14)),
              ],
              const SizedBox(height: 7),
              Align(alignment: Alignment.centerRight, child: TextButton.icon(
                onPressed: () => _openBorrowerProfile(item),
                icon: const Icon(Icons.chevron_right),
                label: const Text('View profile'),
              )),
            ])),
          )).toList());
        }),
      ]);

  Widget _loanList() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        QcDesign.heading('Loan applications', subtitle: 'Approve, reject and disburse'),
        const QcSectionLabel('Pending applications'),
        _load(_pendingLoans, (rows) => rows.isEmpty
          ? _empty('No pending loan applications.')
          : Column(children: rows.map((loan) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: QcDesign.card(child: Column(children: [
                Row(children: [
                  Expanded(child: Text(_s(loan, 'borrowerName', _s(loan, 'borrowerCode')),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                  const QcSmallStatus('Pending'),
                ]),
                QcDesign.labeledValue('Amount requested', _money(loan['requestedAmount'])),
                QcDesign.labeledValue('Purpose', loan['purpose']),
                QcDesign.labeledValue('Guarantor', loan['guarantorFullName']),
                const SizedBox(height: 8),
                QcPrimaryButton('Review application', icon: Icons.description_outlined,
                  onPressed: () => _openLoanReview(loan)),
              ])),
            )).toList())),
        const QcSectionLabel('Ready to disburse'),
        _tile('Disburse with OTP', 'Open OTP verification design / live flow',
          Icons.lock_outline, _openOtpDesign),
        const QcSectionLabel('Active loans'),
        _load(_activeLoans, (rows) => rows.isEmpty ? _empty('No active loans.') :
          Column(children: rows.map((loan) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _tile(_s(loan,'loanCode','Loan'),
              'Outstanding: ${_money(loan['outstandingBalance'])}',
              Icons.account_balance_wallet_outlined, () => _openLoanDetails(loan)),
          )).toList())),
      ]);

  Widget _assignments() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (_demo) ...[
          QcDesign.heading('Assign borrowers', subtitle: 'Route borrowers to collectors'),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _demoCollector,
            decoration: const InputDecoration(labelText: 'Assign to field collector', border: OutlineInputBorder()),
            items: ['Collector 1', 'Collector 2'].map((x) => DropdownMenuItem(value: x, child: Text(x))).toList(),
            onChanged: (x) { if (x != null) setState(() => _demoCollector = x); },
          ),
          const QcSectionLabel('Unassigned borrowers · example only'),
          for (final loan in ManagerDemoData.loans.where((e) => e['status'] == 'ACTIVE' || e['status'] == 'APPROVED'))
            Padding(padding: const EdgeInsets.only(bottom: 10), child: QcDesign.card(
              child: CheckboxListTile(contentPadding: EdgeInsets.zero,
                title: Text('${loan['borrowerName'] ?? loan['borrowerCode']}'),
                subtitle: Text('${loan['loanCode']} · Galle'),
                value: _demoSelections.contains('${loan['loanCode']}'),
                onChanged: (selected) {
                  setState(() {
                    if (selected == true) {
                      _demoSelections.add('${loan['loanCode']}');
                    } else {
                      _demoSelections.remove('${loan['loanCode']}');
                    }
                  });
                },
              ),
            )),
          QcPrimaryButton('Assign ${_demoSelections.length} borrowers (preview)',
            icon: Icons.person_add_alt_outlined,
            onPressed: () => _notice('Preview only: ${_demoSelections.length} borrowers selected for $_demoCollector. Nothing saved.')),
          const SizedBox(height: 20),
        ] else ...[
        QcDesign.heading('Assign borrowers', subtitle: 'Connect active loans to collectors'),
        const SizedBox(height: 10),
        const Text('The current backend assigns a collector to a loan (not directly to a borrower). Use a valid collector user ID.',
            style: TextStyle(color: QcDesign.grey)),
        const SizedBox(height: 14),
        _load(_activeLoans, (rows) => rows.isEmpty ? _empty('No active loans to assign.') :
          Column(children: rows.map((loan) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _tile(_s(loan, 'loanCode', 'Loan'),
                'Collector: ${_s(loan, 'assignedCollectorName', _s(loan, 'assignedCollectorUserId', 'Not assigned'))}',
                Icons.person_add_alt_1_outlined,
                () => _assignCollector(loan)),
          )).toList())),
        ],
      ]);

  Future<void> _assignCollector(Map<String, dynamic> loan) async {
    if (_demo) { _notice('Preview only. No assignment saved.'); return; }
    final id = loan['id'] ?? loan['loanId'];
    if (id == null) {
      _notice('Loan ID is unavailable in this API response.');
      return;
    }
    final collector = TextEditingController();
    final collectorId = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Assign ${_s(loan, 'loanCode', 'loan')}'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Enter a valid collector user ID. This action changes the real database.'),
          TextField(controller: collector, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Collector User ID')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () {
            final parsed = int.tryParse(collector.text.trim());
            if (parsed != null && parsed > 0) Navigator.pop(ctx, parsed);
          }, child: const Text('Assign')),
        ],
      ),
    );
    if (collectorId == null || !mounted) return;
    try {
      await _request('PUT', '/manager/collector-assignments/loans/$id',
          body: {'collectorUserId': collectorId});
      if (!mounted) return;
      _notice('Collector assigned successfully.');
      setState(_reload);
    } catch (e) {
      if (mounted) _notice('Assignment failed: $e');
    }
  }

  Widget _reports() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        QcDesign.heading('Reports', subtitle: 'Loans, collections, borrowers'),
        QcDesign.gap,
        _load(_dashboard, (data) => QcDesign.card(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Portfolio summary', style: TextStyle(fontWeight: FontWeight.bold)),
            QcDesign.labeledValue('Disbursed', _money(data['totalDisbursed'])),
            QcDesign.labeledValue('Collected', _money(data['totalCollected'])),
            QcDesign.labeledValue('Outstanding', _money(data['totalOutstanding'])),
          ],
        ))),
        QcDesign.gap,
        _tile('Loans report', 'Active loans', Icons.description_outlined,
            () => _open(ManagerReportsScreen(token: widget.session.token))),
        QcDesign.gap,
        _tile('Collections report', 'Daily and partial payments', Icons.bar_chart_outlined,
            () => _open(ManagerReportsScreen(token: widget.session.token))),
        QcDesign.gap,
        _tile('Overdue report', 'Late installments by borrower', Icons.access_time_outlined,
            () => _open(ManagerOverdueDesignPage(demo: _demo))),
        QcDesign.gap,
        _tile('Bank reconciliation', 'Payments vs deposits', Icons.account_balance_outlined,
            _openReconciliationDesign),
        QcDesign.gap,
        _tile('Penalties', 'Requires penalty transaction API', Icons.warning_amber_outlined,
            _openPenalties),
      ]);

  Widget _empty(String message) => QcDesign.card(child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Center(child: Text(message, style: const TextStyle(color: QcDesign.grey)))));

  void _notice(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    const nav = [
      NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
      NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'Borrowers'),
      NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Loans'),
      NavigationDestination(icon: Icon(Icons.person_add_alt_outlined), selectedIcon: Icon(Icons.person_add_alt), label: 'Assign'),
      NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Reports'),
    ];
    final screens = [_home, _borrowerDirectory, _loanList, _assignments, _reports];
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: QcDesign.green),
        scaffoldBackgroundColor: QcDesign.canvas,
        appBarTheme: const AppBarTheme(backgroundColor: QcDesign.canvas, foregroundColor: QcDesign.ink, elevation: 0),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('QuickCash', style: TextStyle(color: QcDesign.green, fontWeight: FontWeight.w900)),
          actions: [
            PopupMenuButton<bool>(
              tooltip: 'Display mode',
              icon: Icon(_demo ? Icons.visibility_outlined : Icons.more_vert),
              onSelected: _setDemo,
              itemBuilder: (context) => const [
                PopupMenuItem(value: false, child: Text('Use live backend data')),
                PopupMenuItem(value: true, child: Text('Show sample design (no writes)')),
              ],
            ),
            IconButton(tooltip: 'Refresh', icon: const Icon(Icons.refresh), onPressed: () => setState(_reload)),
            IconButton(tooltip: 'Sign out', icon: const Icon(Icons.logout), onPressed: () => Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false)),
          ],
        ),
        body: RefreshIndicator(onRefresh: _refresh, child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(17, 10, 17, 22),
          children: [if (_demo) const QcDemoNotice(), screens[_tab]()],
        )),
        bottomNavigationBar: NavigationBarTheme(
          data: NavigationBarThemeData(
            labelTextStyle: WidgetStateProperty.all(
              const TextStyle(color: QcDesign.ink, fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
          child: NavigationBar(
            height: 78, backgroundColor: Colors.white, indicatorColor: QcDesign.mint,
            selectedIndex: _tab, destinations: nav,
            onDestinationSelected: (index) => setState(() => _tab = index),
          ),
        ),
      ),
    );
  }
}

class _ManagerListPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final Future<List<Map<String, dynamic>>> future;
  final String actionLabel;
  final void Function(Map<String, dynamic>) onAction;
  final void Function(Map<String, dynamic>) onDetails;
  const _ManagerListPage({required this.title, required this.subtitle, required this.future,
    required this.actionLabel, required this.onAction, required this.onDetails});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: QcDesign.canvas,
        appBar: AppBar(title: Text(title)),
        body: FutureBuilder<List<Map<String, dynamic>>>(future: future, builder: (ctx, snap) {
          if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
          if (snap.hasError) return Center(child: Text('${snap.error}'));
          final rows = snap.data ?? [];
          if (rows.isEmpty) return const Center(child: Text('No pending applications'));
          return ListView(padding: const EdgeInsets.all(16), children: [
            QcDesign.heading(title, subtitle: subtitle), const SizedBox(height: 18),
            ...rows.map((item) => Padding(padding: const EdgeInsets.only(bottom: 12), child: QcDesign.card(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [Expanded(child: Text('${item['fullName'] ?? item['loanCode'] ?? 'Application'}',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17))),
                  QcDesign.badge('${item['status'] ?? 'Pending'}')]),
                QcDesign.gap,
                QcDesign.labeledValue('Email / Borrower', item['email'] ?? item['borrowerCode']),
                QcDesign.labeledValue('NIC / Amount', item['nic'] ?? item['requestedAmount']),
                const SizedBox(height: 8),
                OutlinedButton(onPressed: () => onDetails(item), child: const Text('View details')),
                const SizedBox(height: 5),
                FilledButton(onPressed: () => onAction(item), child: Text(actionLabel)),
              ]),
            ))),
          ]);
        }),
      );
}

