import 'package:flutter/material.dart';

import 'admin_api.dart';
import 'admin_widgets.dart';
import 'admin_create_manager_page.dart';
import 'admin_manager_detail_page.dart';
import 'admin_collector_detail_page.dart';
import 'admin_pending_page.dart';
import 'admin_complaints_page.dart';
import 'admin_create_collector_page.dart';

class AdminStaffPage extends StatefulWidget {
  final AdminApi api;
  const AdminStaffPage({super.key, required this.api});
  @override
  State<AdminStaffPage> createState() => _AdminStaffPageState();
}

class _AdminStaffPageState extends State<AdminStaffPage> {
  int _tab = 0;
  String _query = '';
  String _filter = 'ALL';
  late Future<List<Map<String, dynamic>>> _managers;
  late Future<List<Map<String, dynamic>>> _collectors;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _managers = widget.api.list('/owner/managers');
    _collectors = widget.api.list('/manager/collectors/available');
  }

  void _refresh() => setState(_load);

  bool _matches(Map<String, dynamic> data) {
    final query = _query.toLowerCase().trim();
    if (query.isEmpty) return true;
    return [
      data['fullName'],
      data['email'],
      data['phone'],
    ].any((value) => (value?.toString() ?? '').toLowerCase().contains(query));
  }

  Future<void> _createManager() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminCreateManagerPage(api: widget.api),
      ),
    );
    if (created == true) {
      _refresh();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Manager account created successfully.'),
          ),
        );
      }
    }
  }

  Widget _managerList() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              'Managers',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          FilledButton.icon(
            onPressed: _createManager,
            icon: const Icon(Icons.add),
            label: const Text('Create'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        children: ['ALL', 'ACTIVE', 'SUSPENDED']
            .map(
              (filter) => ChoiceChip(
                label: Text(filter),
                selected: _filter == filter,
                onSelected: (_) => setState(() => _filter = filter),
              ),
            )
            .toList(),
      ),
      const SizedBox(height: 10),
      qcLoad(_managers, (managers) {
        final visible = managers
            .where(
              (manager) =>
                  _matches(manager) &&
                  (_filter == 'ALL' || '${manager['status']}' == _filter),
            )
            .toList();
        if (visible.isEmpty) return qcEmpty('No matching managers found.');
        return Column(
          children: visible
              .map(
                (manager) => qcCard(
                  InkWell(
                    onTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AdminManagerDetailPage(
                            api: widget.api,
                            manager: manager,
                          ),
                        ),
                      );
                      if (mounted) _refresh();
                    },
                    child: Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: Color(0xFFE1F2E9),
                          child: Icon(Icons.person_outline, color: qcGreen),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                qcText(manager['fullName']),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                qcText(manager['email']),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: qcMuted,
                                ),
                              ),
                              Text(
                                qcPhoneMasked(manager['phone']),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: qcMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        qcStatus(
                          qcText(manager['status'], fallback: 'UNKNOWN'),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        );
      }),
    ],
  );

  Widget _collectorList() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              'Collectors',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AdminCreateCollectorPage(),
              ),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Create'),
          ),
        ],
      ),
      const SizedBox(height: 7),
      const Text(
        'Only ACTIVE collectors are returned by the current API. '
        'Suspended collectors cannot be listed yet. Search is limited to returned fields.',
        style: TextStyle(color: qcMuted),
      ),
      const SizedBox(height: 12),
      qcLoad(_collectors, (collectors) {
        final visible = collectors.where(_matches).toList();
        if (visible.isEmpty) {
          return qcEmpty('No matching active collectors found.');
        }
        return Column(
          children: visible
              .map(
                (collector) => qcCard(
                  InkWell(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminCollectorDetailPage(collector: collector),
                      ),
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          child: Icon(Icons.delivery_dining_outlined),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            qcText(collector['fullName']),
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        qcStatus(
                          qcText(collector['status'], fallback: 'ACTIVE'),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        );
      }),
      const SizedBox(height: 10),
      qcUnavailable(
        'Collector account control — API pending',
        'Create, suspend, reactivate and list suspended collectors need OWNER-only endpoints. '
            'An account is never created by the UI preview alone.',
        Icons.shield_outlined,
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      qcPageTitle(
        'Staff management',
        'OWNER-only account access and approvals',
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final item in const <(int, String, IconData)>[
              (0, 'Managers', Icons.supervisor_account_outlined),
              (1, 'Collectors', Icons.local_shipping_outlined),
              (2, 'Requests', Icons.pending_actions_outlined),
              (3, 'Complaints', Icons.report_problem_outlined),
            ])
              Padding(
                padding: const EdgeInsets.only(right: 7),
                child: ChoiceChip(
                  avatar: Icon(item.$3, size: 17),
                  label: Text(item.$2),
                  selected: _tab == item.$1,
                  onSelected: (_) => setState(() {
                    _tab = item.$1;
                    _query = '';
                  }),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 15),
      if (_tab < 2) ...[
        TextField(
          onChanged: (value) => setState(() => _query = value),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            labelText: 'Search by name, phone or email',
            helperText: 'No staff IDs need to be typed.',
          ),
        ),
        const SizedBox(height: 16),
      ],
      if (_tab == 0) _managerList(),
      if (_tab == 1) _collectorList(),
      if (_tab == 2) const AdminPendingPage(),
      if (_tab == 3) const AdminComplaintsPage(),
    ],
  );
}
