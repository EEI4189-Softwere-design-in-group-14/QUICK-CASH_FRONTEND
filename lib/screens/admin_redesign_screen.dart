import 'package:flutter/material.dart';
import '../core/api_client.dart';
import 'login_screen.dart';

/// OWNER role: live Manager accounts, portfolio reports and audit logs.
class AdminRedesignScreen extends StatefulWidget {
  final UserSession session;
  const AdminRedesignScreen({super.key, required this.session});
  @override
  State<AdminRedesignScreen> createState() => _AdminRedesignScreenState();
}

class _AdminRedesignScreenState extends State<AdminRedesignScreen> {
  static const green = Color(0xFF087355);
  static const deep = Color(0xFF07523D);
  static const ink = Color(0xFF173448);
  static const grey = Color(0xFF445650);
  static const mint = Color(0xFFE7F4EB);
  static const canvas = Color(0xFFF6F9F7);
  static const outline = Color(0xFFDEE8E2);

  int _tab = 0;
  int? _savingManagerId;
  String _search = '';
  late Future<Map<String, dynamic>> _dashboard;
  late Future<List<Map<String, dynamic>>> _managers;
  late Future<List<Map<String, dynamic>>> _loans;
  late Future<List<Map<String, dynamic>>> _payments;
  late Future<List<Map<String, dynamic>>> _audits;

  @override
  void initState() { super.initState(); _load(); }
  void _load() {
    _dashboard = _getMap('/manager/dashboard');
    _managers = _getList('/owner/managers');
    _loans = _getList('/manager/reports/active-loans');
    _payments = _getList('/manager/reports/payments');
    _audits = _getList('/manager/audit-logs');
  }

  Future<dynamic> _api(String method, String path, {Map<String, dynamic>? body}) async {
    final api = ApiClient();
    try { return await api.request(method, path, token: widget.session.token, body: body); }
    finally { api.close(); }
  }
  Future<Map<String, dynamic>> _getMap(String path) async {
    final result = await _api('GET', path);
    if (result is Map) return Map<String, dynamic>.from(result);
    throw const ApiException('Unexpected dashboard response');
  }
  Future<List<Map<String, dynamic>>> _getList(String path) async {
    final result = await _api('GET', path);
    if (result is List) {
      return result.whereType<Map>()
          .map((x) => Map<String, dynamic>.from(x)).toList();
    }
    throw const ApiException('Unexpected list response');
  }
  Future<void> _refresh() async {
    setState(_load);
    try { await _dashboard; } catch (_) { /* FutureBuilder presents errors */ }
  }
  String _value(Object? v, [String fallback = '-']) =>
      v == null || v.toString().trim().isEmpty ? fallback : v.toString();
  String _money(Object? v) {
    final n = num.tryParse(_value(v, ''));
    if (n == null) return 'LKR -';
    final parts = n.toStringAsFixed(2).split('.');
    final formatted = parts[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    return 'LKR $formatted.${parts[1]}';
  }
  Widget _box(Widget child) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white,
      borderRadius: BorderRadius.circular(17), border: Border.all(color: outline)),
    child: child);
  Widget _heading(String title, String subtitle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.w800)),
      const SizedBox(height: 5),
      Text(subtitle, style: const TextStyle(color: grey, fontSize: 15)),
    ]);
  Widget _field(String label, Object? value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Text(label, style: const TextStyle(
        color: grey, fontSize: 14, fontWeight: FontWeight.w600))),
      Expanded(flex: 2, child: Text(_value(value), textAlign: TextAlign.end,
        style: const TextStyle(color: ink, fontSize: 15, fontWeight: FontWeight.w600))),
    ]));
  Widget _tile(String title, String detail, IconData icon, VoidCallback action) =>
    _box(InkWell(onTap: action, child: Row(children: [
      Container(width: 45, height: 45,
        decoration: BoxDecoration(color: mint, borderRadius: BorderRadius.circular(11)),
        child: Icon(icon, color: green, size: 25)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(detail, style: const TextStyle(color: grey, fontSize: 14)),
      ])),
      const Icon(Icons.chevron_right, color: green),
    ])));
  Widget _metric(String title, String value, IconData icon) =>
    _box(Column(mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: green, size: 24),
        const SizedBox(height: 8),
        Text(title, maxLines: 2, style: const TextStyle(color: ink,
          fontSize: 15, fontWeight: FontWeight.w600)),
        const SizedBox(height: 7),
        FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
          child: Text(value, style: const TextStyle(
            color: ink, fontSize: 24, fontWeight: FontWeight.w900))),
      ]));
  Widget _empty(String message) => _box(Padding(
    padding: const EdgeInsets.symmetric(vertical: 20),
    child: Text(message, textAlign: TextAlign.center,
      style: const TextStyle(color: grey, fontSize: 15))));
  Widget _future<T>(Future<T> future, Widget Function(T value) render) =>
    FutureBuilder<T>(future: future, builder: (ctx, snap) {
      if (snap.connectionState != ConnectionState.done) {
        return const Padding(padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()));
      }
      if (snap.hasError) {
        return _box(Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Could not load data', style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w800, color: ink)),
            const SizedBox(height: 8),
            Text('${snap.error}', style: const TextStyle(color: grey, fontSize: 14)),
            TextButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh),
              label: const Text('Retry')),
          ]));
      }
      return render(snap.data as T);
    });

  Widget _home() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _heading('Hello, ${widget.session.name}',
      'ADMIN / OWNER  •  ${widget.session.email}'),
    const SizedBox(height: 17),
    _future(_dashboard, (data) => Column(children: [
      Container(width: double.infinity, padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: deep, borderRadius: BorderRadius.circular(18)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Outstanding portfolio', style: TextStyle(
            fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
          const SizedBox(height: 8),
          FittedBox(fit: BoxFit.scaleDown,
            child: Text(_money(data['totalOutstanding']), style: const TextStyle(
              fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white))),
          const Divider(height: 29, color: Colors.white38),
          Text('Disbursed: ${_money(data['totalDisbursed'])}',
            style: const TextStyle(color: Colors.white, fontSize: 15)),
          const SizedBox(height: 6),
          Text('Collected: ${_money(data['totalCollected'])}',
            style: const TextStyle(color: Colors.white, fontSize: 15)),
        ])),
      const SizedBox(height: 12),
      GridView.count(crossAxisCount: 2, childAspectRatio: 1.08,
        crossAxisSpacing: 11, mainAxisSpacing: 11,
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        children: [
          _metric('Borrowers', _value(data['totalBorrowers'], '0'), Icons.people_outline),
          _metric('Total loans', _value(data['totalLoans'], '0'), Icons.receipt_long_outlined),
          _metric('Active loans', _value(data['activeLoans'], '0'), Icons.account_balance_wallet_outlined),
          _metric('Pending loans', _value(data['pendingLoans'], '0'), Icons.pending_actions_outlined),
        ]),
    ])),
    const SizedBox(height: 12),
    _future(_managers, (items) => _box(Row(children: [
      const Icon(Icons.manage_accounts_outlined, size: 25, color: green),
      const SizedBox(width: 12),
      Expanded(child: Text('Manager accounts: ${items.length}',
        style: const TextStyle(fontSize: 17, color: ink, fontWeight: FontWeight.w800))),
      Text('Active: ${items.where((x) => x['status'] == 'ACTIVE').length}',
        style: const TextStyle(fontSize: 14, color: green, fontWeight: FontWeight.w700)),
    ]))),
    const SizedBox(height: 22),
    const Text('Admin tasks', style: TextStyle(
      fontSize: 19, color: ink, fontWeight: FontWeight.w800)),
    const SizedBox(height: 12),
    _tile('Manage managers', 'Create, list, suspend or reactivate',
      Icons.manage_accounts_outlined, () => setState(() => _tab = 1)),
    const SizedBox(height: 11),
    _tile('System reports', 'Loan and collection overview',
      Icons.bar_chart_outlined, () => setState(() => _tab = 2)),
    const SizedBox(height: 11),
    _tile('Audit logs', 'View actions recorded by the system',
      Icons.fact_check_outlined, () => setState(() => _tab = 3)),
  ]);

  Future<void> _createManager() async {
    final result = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => _CreateManagerPage(token: widget.session.token)));
    if (result == true && mounted) {
      await _refresh();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Manager account created successfully')));
      }
    }
  }
  Future<void> _changeManager(Map<String, dynamic> manager) async {
    final id = manager['userId'] is num
        ? (manager['userId'] as num).toInt()
        : int.tryParse(_value(manager['userId'], ''));
    if (id == null || _savingManagerId != null) return;
    final active = manager['status'] == 'ACTIVE';
    final next = active ? 'SUSPENDED' : 'ACTIVE';
    final verb = active ? 'Suspend' : 'Reactivate';
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('$verb manager?'),
        content: Text('$verb ${_value(manager['fullName'])}?\n'
          'This updates the real database account status.',
          style: const TextStyle(fontSize: 16)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true),
            child: Text('Confirm $verb')),
        ]));
    if (yes != true || !mounted) return;
    setState(() => _savingManagerId = id);
    try {
      await _api('PATCH', '/owner/managers/$id/status',
        body: {'status': next});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Manager status changed to $next')));
        await _refresh();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Manager update failed: $error')));
      }
    } finally {
      if (mounted) setState(() => _savingManagerId = null);
    }
  }
  Future<void> _managerDetails(Map<String, dynamic> manager) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => SafeArea(child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
      child: Column(mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_value(manager['fullName']), style: const TextStyle(
            fontSize: 21, fontWeight: FontWeight.w800, color: ink)),
          const SizedBox(height: 14),
          _field('Email', manager['email']),
          _field('Phone', manager['phone']),
          _field('Role', manager['role']),
          _field('Status', manager['status']),
          const SizedBox(height: 10),
          SizedBox(width: double.infinity, child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: green,
              minimumSize: const Size.fromHeight(52)),
            onPressed: () {
              Navigator.pop(ctx);
              _changeManager(manager);
            },
            child: Text(manager['status'] == 'ACTIVE'
              ? 'Suspend account' : 'Reactivate account',
              style: const TextStyle(fontSize: 16)))),
        ]),
    )));

  Widget _managerCard(Map<String, dynamic> manager) {
    final active = manager['status'] == 'ACTIVE';
    return Padding(padding: const EdgeInsets.only(bottom: 11),
      child: _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_value(manager['fullName']), style: const TextStyle(
          color: ink, fontSize: 17, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(_value(manager['email']), style: const TextStyle(
          color: grey, fontSize: 14)),
        const SizedBox(height: 8),
        Text(active ? 'ACTIVE' : _value(manager['status']),
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800,
            color: active ? green : const Color(0xFFB05E14))),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: OutlinedButton(
            onPressed: () => _managerDetails(manager),
            child: const Text('Details', style: TextStyle(fontSize: 15)))),
          const SizedBox(width: 10),
          Expanded(child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: green),
            onPressed: _savingManagerId == null
              ? () => _changeManager(manager) : null,
            child: Text(active ? 'Suspend' : 'Reactivate',
              style: const TextStyle(fontSize: 15)))),
        ]),
      ])));
  }

  Widget _managersPage() => Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      _heading('Manager accounts', 'Create and manage manager access'),
      const SizedBox(height: 14),
      SizedBox(width: double.infinity, child: FilledButton.icon(
        onPressed: _createManager,
        style: FilledButton.styleFrom(backgroundColor: green,
          minimumSize: const Size.fromHeight(52)),
        icon: const Icon(Icons.person_add_alt_1_outlined),
        label: const Text('Create manager', style: TextStyle(fontSize: 16)))),
      const SizedBox(height: 14),
      TextField(
        onChanged: (value) => setState(() => _search = value.toLowerCase().trim()),
        style: const TextStyle(fontSize: 16),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search, color: green),
          hintText: 'Search name or email',
          hintStyle: const TextStyle(color: grey, fontSize: 15),
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(13)))),
      const SizedBox(height: 14),
      _future(_managers, (items) {
        final filtered = items.where((x) =>
          _value(x['fullName'], '').toLowerCase().contains(_search) ||
          _value(x['email'], '').toLowerCase().contains(_search)).toList();
        if (filtered.isEmpty) return _empty('No matching manager accounts.');
        return Column(children: filtered.map(_managerCard).toList());
      }),
    ]);

  Widget _reportsPage() => Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      _heading('System reports', 'Live portfolio, active loans and collections'),
      const SizedBox(height: 14),
      _future(_dashboard, (d) => _box(Column(children: [
        _field('Disbursed', _money(d['totalDisbursed'])),
        _field('Collected', _money(d['totalCollected'])),
        _field('Outstanding', _money(d['totalOutstanding'])),
        _field('Total loans', d['totalLoans']),
      ]))),
      const SizedBox(height: 22),
      const Text('Active loans', style: TextStyle(
        color: ink, fontSize: 19, fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      _future(_loans, (items) => items.isEmpty ? _empty('No active loans.')
        : Column(children: items.map((x) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _box(Column(children: [
            _field('Loan', x['loanCode']),
            _field('Borrower', x['borrowerCode']),
            _field('Outstanding', _money(x['outstandingBalance'])),
          ])))).toList())),
      const SizedBox(height: 20),
      const Text('Payment records', style: TextStyle(
        color: ink, fontSize: 19, fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      _future(_payments, (items) => items.isEmpty ? _empty('No recorded payments.')
        : Column(children: items.take(30).map((x) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _box(Column(children: [
            _field('Loan', x['loanCode']),
            _field('Amount', _money(x['amount'])),
            _field('Date', _value(x['paymentDate']).replaceFirst('T', ' ')),
            _field('Status', x['status']),
          ])))).toList())),
    ]);

  Widget _auditPage() => Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      _heading('Audit logs', 'Recorded actions and actor details'),
      const SizedBox(height: 14),
      _future(_audits, (items) => items.isEmpty ? _empty('No audit entries.')
        : Column(children: items.take(100).map((x) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.fact_check_outlined, color: green, size: 27),
              const SizedBox(width: 9),
              Expanded(child: Text(_value(x['action']), style: const TextStyle(
                color: ink, fontSize: 17, fontWeight: FontWeight.w800))),
            ]),
            const SizedBox(height: 10),
            _field('Actor', x['actorEmail']),
            _field('Role', x['actorRole']),
            _field('Entity', x['entityType']),
            _field('Reference', x['referenceCode']),
            _field('Time', _value(x['createdAt']).replaceFirst('T', ' ')),
            if (x['description'] != null)
              Text(_value(x['description']), style: const TextStyle(
                color: grey, fontSize: 15)),
          ])))).toList())),
    ]);

  Future<void> _showAccess() => showDialog<void>(
    context: context, builder: (ctx) => AlertDialog(
      title: const Text('Owner access'),
      content: const Text('OWNER can manage manager accounts, view system '
        'reports and inspect audit logs. JWT and role-based access control '
        'are enforced by the backend.', style: TextStyle(fontSize: 16)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx),
          child: const Text('Close')),
      ]));

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[_home(), _managersPage(), _reportsPage(), _auditPage()];
    return Theme(data: Theme.of(context).copyWith(
      scaffoldBackgroundColor: canvas,
      appBarTheme: const AppBarTheme(
        backgroundColor: canvas, foregroundColor: ink)),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('QuickCash', style: TextStyle(
            color: green, fontSize: 21, fontWeight: FontWeight.w900)),
          actions: [
            IconButton(tooltip: 'Owner access', onPressed: _showAccess,
              icon: const Icon(Icons.shield_outlined)),
            IconButton(tooltip: 'Refresh', onPressed: _refresh,
              icon: const Icon(Icons.refresh)),
            IconButton(tooltip: 'Sign out', onPressed: () =>
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false), icon: const Icon(Icons.logout_outlined)),
          ]),
        body: RefreshIndicator(onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(17, 12, 17, 22),
            children: [pages[_tab]])),
        bottomNavigationBar: NavigationBarTheme(
          data: NavigationBarThemeData(
            labelTextStyle: WidgetStateProperty.all(const TextStyle(
              fontSize: 14, fontWeight: FontWeight.w700, color: ink))),
          child: NavigationBar(height: 78,
            backgroundColor: Colors.white, indicatorColor: mint,
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined, size: 26),
                selectedIcon: Icon(Icons.home, size: 26), label: 'Home'),
              NavigationDestination(icon: Icon(Icons.manage_accounts_outlined, size: 26),
                selectedIcon: Icon(Icons.manage_accounts, size: 26), label: 'Managers'),
              NavigationDestination(icon: Icon(Icons.bar_chart_outlined, size: 26),
                selectedIcon: Icon(Icons.bar_chart, size: 26), label: 'Reports'),
              NavigationDestination(icon: Icon(Icons.fact_check_outlined, size: 26),
                selectedIcon: Icon(Icons.fact_check, size: 26), label: 'Audit'),
            ]))));
  }
}

/// Separate create-account form; requires an explicit confirmation before POST.
class _CreateManagerPage extends StatefulWidget {
  final String token;
  const _CreateManagerPage({required this.token});
  @override
  State<_CreateManagerPage> createState() => _CreateManagerPageState();
}
class _CreateManagerPageState extends State<_CreateManagerPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _saving = false;
  bool _hidePassword = true;
  String? _error;

  @override
  void dispose() {
    _name.dispose(); _email.dispose(); _phone.dispose(); _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final yes = await showDialog<bool>(context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create manager?'),
        content: Text('Create an ACTIVE manager account for ${_email.text.trim()}? '
          'This will update the real database.', style: const TextStyle(fontSize: 16)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Create')),
        ]));
    if (yes != true || !mounted) return;
    setState(() { _saving = true; _error = null; });
    final api = ApiClient();
    try {
      await api.request('POST', '/owner/managers', token: widget.token,
        body: {
          'fullName': _name.text.trim(),
          'email': _email.text.trim().toLowerCase(),
          'phone': _phone.text.trim(),
          'password': _password.text,
        });
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      api.close();
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Create manager')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(19),
      child: Form(key: _form, child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('New manager account', style: TextStyle(
            fontSize: 23, color: Color(0xFF173448), fontWeight: FontWeight.w900)),
          const SizedBox(height: 7),
          const Text('Only the Owner can create managers.',
            style: TextStyle(color: Color(0xFF445650), fontSize: 15)),
          const SizedBox(height: 17),
          TextFormField(controller: _name, enabled: !_saving,
            style: const TextStyle(fontSize: 16),
            maxLength: 100,
            decoration: const InputDecoration(labelText: 'Full name'),
            validator: (v) => (v ?? '').trim().isEmpty ? 'Enter a name' : null),
          const SizedBox(height: 9),
          TextFormField(controller: _email, enabled: !_saving,
            style: const TextStyle(fontSize: 16),
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email'),
            validator: (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
              .hasMatch((v ?? '').trim()) ? null : 'Enter a valid email'),
          const SizedBox(height: 14),
          TextFormField(controller: _phone, enabled: !_saving,
            style: const TextStyle(fontSize: 16),
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone'),
            validator: (v) => RegExp(r'^(?:\+94|0)\d{9}$')
              .hasMatch((v ?? '').trim()) ? null : 'Enter a valid Sri Lankan phone'),
          const SizedBox(height: 14),
          TextFormField(controller: _password, enabled: !_saving,
            style: const TextStyle(fontSize: 16),
            obscureText: _hidePassword,
            decoration: InputDecoration(labelText: 'Initial password',
              helperText: '12 to 72 characters',
              suffixIcon: IconButton(
                tooltip: _hidePassword ? 'Show password' : 'Hide password',
                icon: Icon(_hidePassword
                  ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _hidePassword = !_hidePassword))),
            validator: (v) => (v ?? '').length >= 12 && (v ?? '').length <= 72
              ? null : 'Use 12 to 72 characters'),
          const SizedBox(height: 15),
          if (_error != null) ...[
            Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 15)),
            const SizedBox(height: 10),
          ],
          FilledButton.icon(
            onPressed: _saving ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF087355),
              minimumSize: const Size.fromHeight(54)),
            icon: const Icon(Icons.person_add_alt_1),
            label: Text(_saving ? 'Creating...' : 'Create manager',
              style: const TextStyle(fontSize: 16))),
        ]))),
  );
}
