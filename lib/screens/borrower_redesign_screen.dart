import 'package:flutter/material.dart';

import '../core/api_client.dart';
import 'borrower_loan_details_screen.dart';
import 'borrower_payment_history_screen.dart';
import 'borrower_repayment_schedule_screen.dart';
import 'loan_application_screen.dart';
import 'login_screen.dart';

/// Accessible Borrower UI. Values come from authenticated backend requests.
class BorrowerRedesignScreen extends StatefulWidget {
  final UserSession session;
  const BorrowerRedesignScreen({super.key, required this.session});

  @override
  State<BorrowerRedesignScreen> createState() => _BorrowerRedesignScreenState();
}

class _BorrowerRedesignScreenState extends State<BorrowerRedesignScreen> {
  static const green = Color(0xFF087355);
  static const darkGreen = Color(0xFF07523D);
  static const ink = Color(0xFF173448);
  static const secondary = Color(0xFF445650);
  static const mint = Color(0xFFE7F4EB);
  static const canvas = Color(0xFFF6F9F7);
  static const line = Color(0xFFDEE8E2);

  int _tab = 0;
  late Future<Map<String, dynamic>> _dashboard;
  late Future<List<Map<String, dynamic>>> _loans;
  late Future<List<Map<String, dynamic>>> _notifications;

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
    throw const ApiException('Unexpected borrower dashboard response.');
  }

  Future<List<Map<String, dynamic>>> _getList(String path) async {
    final value = await _request(path);
    if (value is List) {
      return value.whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item)).toList();
    }
    throw const ApiException('Unexpected borrower list response.');
  }

  void _load() {
    _dashboard = _getMap('/borrower/dashboard');
    _loans = _getList('/borrower/loans');
    _notifications = _getList('/notifications/my');
  }

  Future<void> _refresh() async {
    setState(_load);
    try {
      await Future.wait<dynamic>([_dashboard, _loans, _notifications]);
    } catch (_) {
      // Each FutureBuilder displays a specific error with retry option.
    }
  }

  static String _value(Object? data, [String empty = '-']) =>
      data == null || data.toString().trim().isEmpty
          ? empty : data.toString();

  static String _money(Object? amount) {
    final number = num.tryParse(_value(amount, ''));
    if (number == null) return 'LKR -';
    final parts = number.toStringAsFixed(2).split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    return 'LKR ${intPart}.${parts[1]}';
  }

  static int? _id(Object? value) =>
      value is num ? value.toInt() : int.tryParse(_value(value, ''));

  Widget _card(Widget child, {EdgeInsets? padding}) => Container(
    padding: padding ?? const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(16),
    ),
    child: child,
  );

  Widget _heading(String title, {String? subtitle}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(
        fontSize: 22, color: ink, fontWeight: FontWeight.w800)),
      if (subtitle != null) ...[
        const SizedBox(height: 5),
        Text(subtitle, style: const TextStyle(
          fontSize: 14, color: secondary, fontWeight: FontWeight.w500)),
      ],
    ],
  );

  Widget _future<T>(Future<T> task, Widget Function(T) render) =>
      FutureBuilder<T>(
        future: task,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: Padding(padding: EdgeInsets.all(30),
                child: CircularProgressIndicator()));
          }
          if (snapshot.hasError) {
            return _card(Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Could not load data', style: TextStyle(
                  color: ink, fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text('${snapshot.error}', style: const TextStyle(
                  color: secondary, fontSize: 14)),
                TextButton.icon(
                  onPressed: _refresh,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try again')),
              ],
            ));
          }
          return render(snapshot.data as T);
        },
      );

  Widget _metric(String label, String value, IconData icon) => _card(
    Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: green, size: 24),
        const SizedBox(height: 8),
        Text(label, maxLines: 2, style: const TextStyle(
          color: ink, fontSize: 15, fontWeight: FontWeight.w600)),
        const SizedBox(height: 7),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value, style: const TextStyle(
            color: ink, fontSize: 23, fontWeight: FontWeight.w900)),
        ),
      ],
    ),
  );

  Widget _action(String title, String description, IconData icon,
      VoidCallback action) => _card(InkWell(
    onTap: action,
    child: Row(children: [
      Container(
        width: 48, height: 48,
        decoration: BoxDecoration(color: mint,
          borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: green, size: 26),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(
            color: ink, fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          Text(description, style: const TextStyle(
            color: secondary, fontSize: 14)),
        ],
      )),
      const Icon(Icons.chevron_right, color: green),
    ]),
  ));

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen));
    if (mounted) _refresh();
  }

  Future<void> _apply() async {
    final submitted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) =>
        LoanApplicationScreen(token: widget.session.token)));
    if (submitted == true && mounted) await _refresh();
  }

  void _details(Map<String, dynamic> loan) {
    final loanId = _id(loan['loanId']);
    if (loanId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Loan ID is unavailable.')));
      return;
    }
    _open(BorrowerLoanDetailsScreen(
      token: widget.session.token, loanId: loanId));
  }

  Widget _home() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _heading('Hello, ${widget.session.name}',
        subtitle: 'BORROWER  •  ${widget.session.email}'),
      const SizedBox(height: 18),
      _future(_dashboard, (data) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: darkGreen, borderRadius: BorderRadius.circular(19)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Outstanding balance', style: TextStyle(
                  color: Colors.white, fontSize: 16,
                  fontWeight: FontWeight.w600)),
                const SizedBox(height: 9),
                FittedBox(fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(_money(data['activeOutstanding']),
                    style: const TextStyle(fontSize: 29,
                      fontWeight: FontWeight.w900, color: Colors.white))),
                const Divider(height: 29, color: Colors.white38),
                Text('Amount paid: ${_money(data['activePaid'])}',
                  style: const TextStyle(fontSize: 15, color: Colors.white)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 1.08,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _metric('Total loans', _value(data['totalLoans'], '0'),
                Icons.receipt_long_outlined),
              _metric('Active loans', _value(data['activeLoans'], '0'),
                Icons.account_balance_wallet_outlined),
              _metric('Active principal', _money(data['activePrincipal']),
                Icons.savings_outlined),
              _metric('Unread alerts', _value(data['unreadNotifications'], '0'),
                Icons.notifications_outlined),
            ],
          ),
        ],
      )),
      const SizedBox(height: 20),
      _heading('Quick actions'),
      const SizedBox(height: 12),
      _action('Apply for a loan', 'Submit an application and guarantor details',
        Icons.add_circle_outline, _apply),
      const SizedBox(height: 10),
      _action('My loans', 'Review balances and loan information',
        Icons.account_balance_wallet_outlined, () => setState(() => _tab = 1)),
      const SizedBox(height: 10),
      _action('Repayment schedule', 'View your next installment dates',
        Icons.calendar_month_outlined, () => setState(() => _tab = 2)),
      const SizedBox(height: 10),
      _action('Payment history', 'See payments and available receipts',
        Icons.history_outlined, () => setState(() => _tab = 3)),
      const SizedBox(height: 20),
      _heading('Active loans'),
      const SizedBox(height: 12),
      _future(_dashboard, (data) {
        final items = data['loans'];
        if (items is! List || items.isEmpty) {
          return _empty('No active loans available.');
        }
        return Column(children: items.whereType<Map>().map((raw) {
          final loan = Map<String, dynamic>.from(raw);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _loanCard(loan, fromDashboard: true),
          );
        }).toList());
      }),
    ],
  );

  Widget _loanCard(Map<String, dynamic> loan, {bool fromDashboard = false}) {
    final amount = fromDashboard
      ? loan['outstandingPrincipal']
      : loan['outstandingBalance'];
    final code = _value(loan['loanCode'], 'Loan');
    return _card(Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          const Icon(Icons.account_balance_wallet_outlined,
            color: green, size: 25),
          const SizedBox(width: 9),
          Expanded(child: Text(code, style: const TextStyle(
            color: ink, fontSize: 17, fontWeight: FontWeight.w800))),
        ]),
        const SizedBox(height: 9),
        Text('Status: ${_value(loan['status'])}', style: const TextStyle(
          color: secondary, fontSize: 15)),
        if (fromDashboard) ...[
          const SizedBox(height: 6),
          Text('Next due: ${_value(loan['nextDueDate'])}',
            style: const TextStyle(color: secondary, fontSize: 15)),
        ],
        const SizedBox(height: 6),
        Text('Outstanding: ${_money(amount)}',
          style: const TextStyle(color: ink,
            fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => _details(loan),
          icon: const Icon(Icons.open_in_new),
          label: const Text('View loan details',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        ),
      ],
    ));
  }

  Widget _loansScreen() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _heading('My loans', subtitle: 'Loan applications, active balances and details'),
      const SizedBox(height: 14),
      _future(_loans, (items) {
        if (items.isEmpty) return _empty('No loans found.');
        return Column(children: items.map((loan) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _loanCard(loan),
        )).toList());
      }),
      const SizedBox(height: 12),
      FilledButton.icon(
        onPressed: _apply,
        style: FilledButton.styleFrom(
          backgroundColor: green, minimumSize: const Size.fromHeight(53)),
        icon: const Icon(Icons.add),
        label: const Text('Apply for a new loan', style: TextStyle(fontSize: 16)),
      ),
    ],
  );

  Widget _scheduleScreen() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _heading('Repayment schedule',
        subtitle: 'Installment dates, paid amounts and remaining balances'),
      const SizedBox(height: 15),
      _action('Open repayment schedule',
        'View detailed schedule from your account',
        Icons.calendar_month_outlined,
        () => _open(BorrowerRepaymentScheduleScreen(token: widget.session.token))),
      const SizedBox(height: 13),
      _card(const Text(
        'Your installment schedule is loaded from the live backend when you open it.',
        style: TextStyle(fontSize: 15, color: secondary))),
    ],
  );

  Widget _paymentsScreen() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _heading('Payment history',
        subtitle: 'View recorded payments and download receipts'),
      const SizedBox(height: 15),
      _action('Open payment history',
        'View payments and securely access PDF receipts',
        Icons.payments_outlined,
        () => _open(BorrowerPaymentHistoryScreen(token: widget.session.token))),
      const SizedBox(height: 13),
      _card(const Text(
        'Payments are recorded by authorized field collectors. No new payment is created on this screen.',
        style: TextStyle(fontSize: 15, color: secondary))),
    ],
  );

  Widget _alertsScreen() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _heading('Notifications',
        subtitle: 'Messages and loan updates sent to your account'),
      const SizedBox(height: 14),
      _future(_notifications, (items) {
        if (items.isEmpty) return _empty('No notifications yet.');
        return Column(children: items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _card(Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(item['read'] == true
                    ? Icons.notifications_none
                    : Icons.notifications_active_outlined,
                  color: green, size: 25),
                const SizedBox(width: 9),
                Expanded(child: Text(_value(item['title'], 'Notification'),
                  style: const TextStyle(fontSize: 17,
                    color: ink, fontWeight: FontWeight.w800))),
              ]),
              const SizedBox(height: 8),
              Text(_value(item['message']), style: const TextStyle(
                fontSize: 15, color: secondary)),
              const SizedBox(height: 8),
              Text(_value(item['createdAt']).replaceFirst('T', ' '),
                style: const TextStyle(fontSize: 14, color: secondary)),
              if (item['read'] != true)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('Unread', style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: green))),
            ],
          )),
        )).toList());
      }),
    ],
  );

  Widget _empty(String message) => _card(Padding(
    padding: const EdgeInsets.symmetric(vertical: 20),
    child: Center(child: Text(message,
      textAlign: TextAlign.center,
      style: const TextStyle(color: secondary, fontSize: 15))),
  ));

  @override
  Widget build(BuildContext context) {
    final sections = <Widget>[
      _home(), _loansScreen(), _scheduleScreen(),
      _paymentsScreen(), _alertsScreen(),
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
            IconButton(
              tooltip: 'Refresh',
              icon: const Icon(Icons.refresh),
              onPressed: _refresh),
            IconButton(
              tooltip: 'Sign out',
              icon: const Icon(Icons.logout_outlined),
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false),
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(17, 12, 17, 22),
            children: [sections[_tab]],
          ),
        ),
        bottomNavigationBar: NavigationBarTheme(
          data: NavigationBarThemeData(
            labelTextStyle: WidgetStateProperty.all(
              const TextStyle(fontSize: 13,
                color: ink, fontWeight: FontWeight.w700)),
          ),
          child: NavigationBar(
            height: 78, backgroundColor: Colors.white, indicatorColor: mint,
            selectedIndex: _tab,
            onDestinationSelected: (index) => setState(() => _tab = index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined, size: 26),
                selectedIcon: Icon(Icons.home, size: 26),
                label: 'Home'),
              NavigationDestination(
                icon: Icon(Icons.account_balance_wallet_outlined, size: 26),
                selectedIcon: Icon(Icons.account_balance_wallet, size: 26),
                label: 'Loans'),
              NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined, size: 26),
                selectedIcon: Icon(Icons.calendar_month, size: 26),
                label: 'Schedule'),
              NavigationDestination(
                icon: Icon(Icons.payments_outlined, size: 26),
                selectedIcon: Icon(Icons.payments, size: 26),
                label: 'Payments'),
              NavigationDestination(
                icon: Icon(Icons.notifications_none, size: 26),
                selectedIcon: Icon(Icons.notifications, size: 26),
                label: 'Alerts'),
            ],
          ),
        ),
      ),
    );
  }
}
