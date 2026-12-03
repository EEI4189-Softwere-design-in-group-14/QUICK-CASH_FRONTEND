import 'package:flutter/material.dart';

import '../core/api_client.dart';
import 'daily_payment_collection_screen.dart';
import 'login_screen.dart';
import 'payment_success_screen.dart';

/// Collector UI: accessible typography, live assigned loans and payments.
/// No sample financial data is used in live mode.
class CollectorRedesignScreen extends StatefulWidget {
  final UserSession session;
  const CollectorRedesignScreen({super.key, required this.session});

  @override
  State<CollectorRedesignScreen> createState() => _CollectorRedesignScreenState();
}

class _CollectorRedesignScreenState extends State<CollectorRedesignScreen> {
  static const green = Color(0xFF087355);
  static const darkGreen = Color(0xFF07523D);
  static const ink = Color(0xFF183235);
  static const muted = Color(0xFF455B58);
  static const mint = Color(0xFFE9F5F0);
  static const canvas = Color(0xFFF6F9F7);
  static const border = Color(0xFFDDE7E2);

  int _tab = 0;
  String _search = '';
  late Future<Map<String, dynamic>> _dashboard;
  late Future<List<Map<String, dynamic>>> _loans;
  late Future<List<Map<String, dynamic>>> _today;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<dynamic> _request(String path) async {
    final api = ApiClient();
    try {
      return await api.request('GET', path, token: widget.session.token);
    } finally {
      api.close();
    }
  }

  Future<Map<String, dynamic>> _getMap(String path) async {
    final value = await _request(path);
    if (value is Map) return Map<String, dynamic>.from(value);
    throw const ApiException('Unexpected collector dashboard response.');
  }

  Future<List<Map<String, dynamic>>> _getList(String path) async {
    final value = await _request(path);
    if (value is List) {
      return value.whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row)).toList();
    }
    throw const ApiException('Unexpected collector list response.');
  }

  void _load() {
    _dashboard = _getMap('/collector/dashboard');
    _loans = _getList('/collector/loans');
    _today = _getList('/collector/collections/today');
  }

  Future<void> _refresh() async {
    setState(_load);
    try {
      await Future.wait<dynamic>([_dashboard, _loans, _today]);
    } catch (_) {
      // The individual FutureBuilder shows the relevant API failure.
    }
  }

  static String _value(Object? value, [String fallback = '-']) =>
      value == null || value.toString().trim().isEmpty
          ? fallback : value.toString();

  static String _money(Object? amount) {
    final value = num.tryParse(_value(amount, ''));
    if (value == null) return 'LKR -';
    final parts = value.toStringAsFixed(2).split('.');
    final digits = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',');
    return 'LKR ' + digits + '.' + parts[1];
  }

  static int? _loanId(Map<String, dynamic> loan) {
    final value = loan['loanId'];
    if (value is int) return value;
    return int.tryParse(_value(value, ''));
  }

  Widget _card(Widget child, {EdgeInsets? padding}) => Container(
    padding: padding ?? const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: border),
    ),
    child: child,
  );

  Widget _heading(String title, {String? subtitle}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(
        color: ink, fontSize: 22, fontWeight: FontWeight.w800)),
      if (subtitle != null) ...[
        const SizedBox(height: 5),
        Text(subtitle, style: const TextStyle(
          color: muted, fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    ],
  );

  Widget _loading<T>(
    Future<T> future,
    Widget Function(T value) build,
  ) => FutureBuilder<T>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      if (snapshot.hasError) {
        return _card(Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Could not load live data',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ink)),
            const SizedBox(height: 8),
            Text(snapshot.error.toString(),
              style: const TextStyle(fontSize: 14, color: muted)),
            TextButton.icon(onPressed: _refresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again')),
          ],
        ));
      }
      return build(snapshot.data as T);
    },
  );

  Widget _stat(String label, String value, IconData icon) => _card(Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(icon, color: green, size: 24),
      const SizedBox(height: 10),
      Text(label, maxLines: 2,
        style: const TextStyle(fontSize: 15,
          color: ink, fontWeight: FontWeight.w600)),
      const SizedBox(height: 7),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(value, style: const TextStyle(
          color: ink, fontSize: 24, fontWeight: FontWeight.w900)),
      ),
    ],
  ));

  Widget _action(String label, String subtitle, IconData icon,
      VoidCallback action) => _card(InkWell(
    onTap: action,
    borderRadius: BorderRadius.circular(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(color: mint,
            borderRadius: BorderRadius.circular(11)),
          child: Icon(icon, color: green, size: 26),
        ),
        const SizedBox(height: 12),
        Text(label, maxLines: 2,
          style: const TextStyle(fontSize: 16,
            color: ink, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        Text(subtitle, maxLines: 3,
          style: const TextStyle(fontSize: 14,
            color: muted, fontWeight: FontWeight.w500)),
      ],
    ),
  ));

  void _showLoans() => setState(() => _tab = 1);
  void _showSearch() => setState(() => _tab = 3);
  void _showToday() => setState(() => _tab = 2);

  Future<void> _open(Widget page) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => page));
    if (mounted) _refresh();
  }

  void _collect([Map<String, dynamic>? loan]) => _open(
    DailyPaymentCollectionScreen(
      token: widget.session.token,
      initialLoanId: loan == null ? null : _loanId(loan),
      initialBorrowerName:
          loan == null ? null : _value(loan['borrowerName'], ''),
    ),
  );

  void _receiptLookup() => _open(
    PaymentReceiptLookupScreen(token: widget.session.token),
  );

  void _loanDetails(Map<String, dynamic> loan) => _open(
    _CollectorLoanDetailPage(
      token: widget.session.token,
      loan: loan,
    ),
  );

  Widget _home() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _heading('Hello, ' + widget.session.name,
        subtitle: 'FIELD COLLECTOR  •  ' + widget.session.email),
      const SizedBox(height: 18),
      _loading(_dashboard, (data) => Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(21),
            decoration: BoxDecoration(color: darkGreen,
              borderRadius: BorderRadius.circular(19)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Collected today', style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                const SizedBox(height: 8),
                FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Text(_money(data['totalCollectedToday']),
                    style: const TextStyle(fontSize: 30,
                      fontWeight: FontWeight.w900, color: Colors.white)),
                ),
                const SizedBox(height: 13),
                const Divider(color: Colors.white38),
                Text('Date: ' + _value(data['date']),
                  style: const TextStyle(color: Colors.white, fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(height: 13),
          GridView.count(
            crossAxisCount: 2, childAspectRatio: 1.20,
            mainAxisSpacing: 11, crossAxisSpacing: 11,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _stat('Assigned active loans',
                _value(data['assignedActiveLoans'], '0'), Icons.assignment_outlined),
              _stat('Payments today',
                _value(data['todayPaymentCount'], '0'), Icons.receipt_long_outlined),
              _stat('Total outstanding',
                _money(data['totalOutstandingBalance']),
                Icons.account_balance_wallet_outlined),
              _stat('My role', 'Collector', Icons.verified_user_outlined),
            ],
          ),
        ],
      )),
      const SizedBox(height: 23),
      _heading('Collector tasks'),
      const SizedBox(height: 12),
      GridView.count(
        crossAxisCount: 2, childAspectRatio: 0.93,
        crossAxisSpacing: 11, mainAxisSpacing: 11,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _action('Assigned loans', 'View your assigned accounts',
            Icons.assignment_turned_in_outlined, _showLoans),
          _action('Collect payment', 'Full or partial payment',
            Icons.payments_outlined, _collect),
          _action('Find borrower', 'Search assigned loans',
            Icons.person_search_outlined, _showSearch),
          _action('Payment receipts', 'Find an existing PDF receipt',
            Icons.picture_as_pdf_outlined, _receiptLookup),
        ],
      ),
      const SizedBox(height: 24),
      _heading('Today’s recorded payments',
        subtitle: 'Accepted payments from the live system'),
      const SizedBox(height: 12),
      _loading(_today, (payments) => _paymentList(payments)),
    ],
  );

  Widget _loanCard(Map<String, dynamic> loan) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: _card(Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          const Icon(Icons.person_outline, color: green, size: 26),
          const SizedBox(width: 11),
          Expanded(child: Text(_value(loan['borrowerName'], 'Borrower'),
            style: const TextStyle(
              color: ink, fontSize: 17, fontWeight: FontWeight.w800))),
        ]),
        const SizedBox(height: 9),
        Text('Loan: ' + _value(loan['loanCode']),
          style: const TextStyle(color: muted, fontSize: 14)),
        const SizedBox(height: 5),
        Text('Outstanding: ' + _money(loan['outstandingBalance']),
          style: const TextStyle(color: ink,
            fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 5),
        Text('Status: ' + _value(loan['status']),
          style: const TextStyle(color: green,
            fontSize: 14, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: OutlinedButton(
            onPressed: () => _loanDetails(loan),
            child: const Text('Details', style: TextStyle(fontSize: 15)),
          )),
          const SizedBox(width: 9),
          Expanded(child: FilledButton(
            onPressed: () => _collect(loan),
            style: FilledButton.styleFrom(backgroundColor: green),
            child: const Text('Collect', style: TextStyle(fontSize: 15)),
          )),
        ]),
      ],
    )),
  );

  Widget _assigned() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _heading('Assigned loans',
        subtitle: 'Active loans assigned to your collector account'),
      const SizedBox(height: 15),
      _loading(_loans, (loans) => loans.isEmpty
        ? _empty('No active loans have been assigned to you.')
        : Column(children: loans.map(_loanCard).toList())),
    ],
  );

  Widget _todayScreen() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _heading('Daily collections',
        subtitle: 'Recorded payments and due worklist status'),
      const SizedBox(height: 14),
      _card(const Row(children: [
        Icon(Icons.info_outline, color: green),
        SizedBox(width: 12),
        Expanded(child: Text(
          'Due and overdue instalment worklists are not connected to '
          'the current API. The list below shows accepted payments today, '
          'not future dues.',
          style: TextStyle(fontSize: 14, color: muted),
        )),
      ])),
      const SizedBox(height: 15),
      _loading(_today, (payments) => _paymentList(payments)),
      const SizedBox(height: 15),
      FilledButton.icon(
        onPressed: _collect,
        icon: const Icon(Icons.add_circle_outline),
        label: const Text('Record daily payment',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        style: FilledButton.styleFrom(
          backgroundColor: green,
          minimumSize: const Size.fromHeight(52)),
      ),
    ],
  );

  Widget _paymentList(List<Map<String, dynamic>> payments) {
    if (payments.isEmpty) return _empty('No accepted payments recorded today.');
    return Column(children: payments.map((payment) => Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: _card(Row(children: [
        const Icon(Icons.check_circle_outline, color: green, size: 27),
        const SizedBox(width: 11),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_value(payment['loanCode'], 'Loan'),
              style: const TextStyle(color: ink,
                fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Text(_value(payment['paymentCode'], 'Accepted payment'),
              style: const TextStyle(color: muted, fontSize: 14)),
          ],
        )),
        const SizedBox(width: 5),
        Text(_money(payment['amount']), style: const TextStyle(
          color: green, fontSize: 15, fontWeight: FontWeight.w800)),
      ])),
    )).toList());
  }

  Widget _searchScreen() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _heading('Find borrower',
        subtitle: 'Search by name or loan code within your assigned loans'),
      const SizedBox(height: 14),
      TextField(
        onChanged: (value) => setState(() => _search = value.toLowerCase().trim()),
        style: const TextStyle(fontSize: 16),
        decoration: InputDecoration(
          hintText: 'Borrower name or loan code',
          hintStyle: const TextStyle(fontSize: 15, color: muted),
          prefixIcon: const Icon(Icons.search, color: green),
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13)),
        ),
      ),
      const SizedBox(height: 15),
      _loading(_loans, (all) {
        final matching = all.where((loan) =>
          _value(loan['borrowerName'], '').toLowerCase().contains(_search)
          || _value(loan['loanCode'], '').toLowerCase().contains(_search)
        ).toList();
        return matching.isEmpty
          ? _empty('No matching assigned loans.')
          : Column(children: matching.map(_loanCard).toList());
      }),
    ],
  );

  Widget _offline() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _heading('Offline payments',
        subtitle: 'Status of offline collections and synchronization'),
      const SizedBox(height: 18),
      _card(const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.cloud_off_outlined, color: green, size: 37),
          SizedBox(height: 12),
          Text('Offline queue not connected',
            style: TextStyle(color: ink,
              fontSize: 18, fontWeight: FontWeight.w800)),
          SizedBox(height: 9),
          Text('The backend has an offline sync endpoint, but this '
            'Flutter screen does not yet save payments locally or '
            'synchronize a queue. Do not assume an offline payment '
            'has been saved until this workflow is implemented and tested.',
            style: TextStyle(color: muted, fontSize: 15, height: 1.4)),
        ],
      )),
      const SizedBox(height: 16),
      OutlinedButton.icon(
        onPressed: _receiptLookup,
        icon: const Icon(Icons.receipt_long_outlined),
        label: const Text('Find an existing receipt',
          style: TextStyle(fontSize: 16)),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52)),
      ),
    ],
  );

  Widget _empty(String message) => _card(Padding(
    padding: const EdgeInsets.symmetric(vertical: 20),
    child: Center(child: Text(message,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 15, color: muted))),
  ));

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      _home(), _assigned(), _todayScreen(), _searchScreen(), _offline(),
    ];
    return Theme(
      data: Theme.of(context).copyWith(
        scaffoldBackgroundColor: canvas,
        appBarTheme: const AppBarTheme(
          backgroundColor: canvas, foregroundColor: ink),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('QuickCash', style: TextStyle(
            color: green, fontSize: 21, fontWeight: FontWeight.w900)),
          actions: [
            IconButton(onPressed: _refresh, tooltip: 'Refresh',
              icon: const Icon(Icons.refresh)),
            IconButton(
              tooltip: 'Sign out',
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              ),
              icon: const Icon(Icons.logout_outlined),
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(17, 12, 17, 22),
            children: [screens[_tab]],
          ),
        ),
        bottomNavigationBar: NavigationBarTheme(
          data: NavigationBarThemeData(
            labelTextStyle: WidgetStateProperty.all(const TextStyle(
              fontSize: 13, fontWeight: FontWeight.w700, color: ink)),
          ),
          child: NavigationBar(
            height: 78,
            backgroundColor: Colors.white,
            indicatorColor: mint,
            selectedIndex: _tab,
            onDestinationSelected: (index) => setState(() => _tab = index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined, size: 26),
                selectedIcon: Icon(Icons.home, size: 26), label: 'Home'),
              NavigationDestination(
                icon: Icon(Icons.assignment_outlined, size: 26),
                selectedIcon: Icon(Icons.assignment, size: 26), label: 'Assigned'),
              NavigationDestination(
                icon: Icon(Icons.today_outlined, size: 26),
                selectedIcon: Icon(Icons.today, size: 26), label: 'Due'),
              NavigationDestination(
                icon: Icon(Icons.search, size: 26),
                selectedIcon: Icon(Icons.person_search, size: 26), label: 'Search'),
              NavigationDestination(
                icon: Icon(Icons.cloud_off_outlined, size: 26),
                selectedIcon: Icon(Icons.cloud_done_outlined, size: 26), label: 'Offline'),
            ],
          ),
        ),
      ),
    );
  }
}

class _CollectorLoanDetailPage extends StatefulWidget {
  final String token;
  final Map<String, dynamic> loan;

  const _CollectorLoanDetailPage({required this.token, required this.loan});

  @override
  State<_CollectorLoanDetailPage> createState() =>
      _CollectorLoanDetailPageState();
}

class _CollectorLoanDetailPageState extends State<_CollectorLoanDetailPage> {
  late Future<List<Map<String, dynamic>>> _payments;

  @override
  void initState() {
    super.initState();
    _payments = _readPayments();
  }

  Future<List<Map<String, dynamic>>> _readPayments() async {
    final loanId = _CollectorRedesignScreenState._loanId(widget.loan);
    if (loanId == null) throw const ApiException('Loan ID is not available.');
    final api = ApiClient();
    try {
      final value = await api.request('GET',
        '/collector/payments/loan/' + loanId.toString(),
        token: widget.token);
      if (value is List) {
        return value.whereType<Map>()
            .map((row) => Map<String, dynamic>.from(row)).toList();
      }
      throw const ApiException('Unexpected payment history response.');
    } finally {
      api.close();
    }
  }

  Future<void> _collect() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => DailyPaymentCollectionScreen(
        token: widget.token,
        initialLoanId: _CollectorRedesignScreenState._loanId(widget.loan),
        initialBorrowerName: _CollectorRedesignScreenState._value(
            widget.loan['borrowerName'], ''),
      ),
    ));
    if (mounted) setState(() => _payments = _readPayments());
  }

  @override
  Widget build(BuildContext context) {
    const green = _CollectorRedesignScreenState.green;
    const ink = _CollectorRedesignScreenState.ink;
    const muted = _CollectorRedesignScreenState.muted;
    final loan = widget.loan;
    return Scaffold(
      appBar: AppBar(title: const Text('Assigned loan details')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(_CollectorRedesignScreenState._value(
            loan['borrowerName'], 'Borrower'),
            style: const TextStyle(fontSize: 23,
              color: ink, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('Loan: ' + _CollectorRedesignScreenState._value(loan['loanCode']),
            style: const TextStyle(color: muted, fontSize: 15)),
          const SizedBox(height: 20),
          Card(child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Outstanding balance',
                style: TextStyle(color: muted, fontSize: 15)),
              const SizedBox(height: 6),
              Text(_CollectorRedesignScreenState._money(loan['outstandingBalance']),
                style: const TextStyle(color: green,
                  fontSize: 27, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              Text('Approved: ' +
                _CollectorRedesignScreenState._money(loan['approvedAmount']),
                style: const TextStyle(color: ink, fontSize: 16)),
              const SizedBox(height: 8),
              Text('Status: ' +
                _CollectorRedesignScreenState._value(loan['status']),
                style: const TextStyle(color: ink, fontSize: 16)),
            ]),
          )),
          const SizedBox(height: 15),
          FilledButton.icon(
            onPressed: _collect,
            style: FilledButton.styleFrom(
              backgroundColor: green,
              minimumSize: const Size.fromHeight(52)),
            icon: const Icon(Icons.payments_outlined),
            label: const Text('Collect payment',
              style: TextStyle(fontSize: 16)),
          ),
          const SizedBox(height: 22),
          const Text('Payment history',
            style: TextStyle(fontSize: 21,
              fontWeight: FontWeight.w800, color: ink)),
          const SizedBox(height: 12),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _payments,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Text('Cannot load payments: ' + snapshot.error.toString(),
                  style: const TextStyle(fontSize: 15, color: muted));
              }
              final payments = snapshot.data ?? [];
              if (payments.isEmpty) {
                return const Text('No recorded payments for this loan.',
                  style: TextStyle(fontSize: 15, color: muted));
              }
              return Column(children: payments.map((p) {
                return Card(child: ListTile(
                  title: Text(_CollectorRedesignScreenState._money(p['amount']),
                    style: const TextStyle(color: ink,
                      fontSize: 17, fontWeight: FontWeight.w800)),
                  subtitle: Text(
                    _CollectorRedesignScreenState._value(p['paymentDate']),
                    style: const TextStyle(color: muted, fontSize: 14)),
                  trailing: const Icon(Icons.receipt_long_outlined,
                    color: green),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => PaymentReceiptScreen(
                      token: widget.token,
                      payment: p,
                      borrowerName: _CollectorRedesignScreenState._value(
                        loan['borrowerName'], ''),
                    ),
                  )),
                ));
              }).toList());
            },
          ),
        ],
      ),
    );
  }
}
