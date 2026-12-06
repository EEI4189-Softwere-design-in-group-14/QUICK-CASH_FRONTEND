import 'package:flutter/material.dart';

import 'admin_api.dart';
import 'admin_widgets.dart';
import 'admin_staff_activity_page.dart';
import 'admin_staff_password_reset_page.dart';

class AdminManagerDetailPage extends StatefulWidget {
  final AdminApi api;
  final Map<String, dynamic> manager;
  const AdminManagerDetailPage({
    super.key,
    required this.api,
    required this.manager,
  });

  @override
  State<AdminManagerDetailPage> createState() => _AdminManagerDetailPageState();
}

class _AdminManagerDetailPageState extends State<AdminManagerDetailPage> {
  late final Map<String, dynamic> _manager = Map<String, dynamic>.from(
    widget.manager,
  );
  bool _saving = false;

  Future<void> _changeStatus() async {
    final id = _manager['userId'];
    if (id is! num || _saving) {
      return;
    }
    final active = '${_manager['status']}'.toUpperCase() == 'ACTIVE';
    final next = active ? 'SUSPENDED' : 'ACTIVE';
    final approved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(active ? 'Suspend manager?' : 'Reactivate manager?'),
        content: Text(
          active
              ? '${qcText(_manager['fullName'])} will lose Manager access. Previous loan and audit records will be preserved.'
              : 'Restore Manager access for ${qcText(_manager['fullName'])}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(active ? 'Suspend account' : 'Reactivate account'),
          ),
        ],
      ),
    );
    if (approved != true || !mounted) return;
    setState(() => _saving = true);
    try {
      await widget.api.setManagerStatus(id.toInt(), next);
      if (!mounted) return;
      setState(() => _manager['status'] = next);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Manager status updated to $next.')),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$error')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Manager profile')),
    backgroundColor: qcBackground,
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        qcCard(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(child: Icon(Icons.person_outline)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      qcText(_manager['fullName']),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  qcStatus(qcText(_manager['status'], fallback: 'UNKNOWN')),
                ],
              ),
              const Divider(height: 25),
              qcDataRow('Role', 'MANAGER'),
              qcDataRow('Email', _manager['email']),
              qcDataRow('Phone', _manager['phone']),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _saving ? null : _changeStatus,
          icon: Icon(
            '${_manager['status']}' == 'ACTIVE'
                ? Icons.person_off_outlined
                : Icons.person_add_alt_1_outlined,
          ),
          label: Text(
            _saving
                ? 'Updating…'
                : ('${_manager['status']}' == 'ACTIVE'
                      ? 'Suspend manager'
                      : 'Reactivate manager'),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AdminStaffActivityPage(
                api: widget.api,
                staffName: qcText(_manager['fullName']),
                email: qcText(_manager['email'], fallback: ''),
              ),
            ),
          ),
          icon: const Icon(Icons.history),
          label: const Text('View account activity'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AdminStaffPasswordResetPage(
                staffName: qcText(_manager['fullName']),
                role: 'MANAGER',
                email: qcText(_manager['email']),
              ),
            ),
          ),
          icon: const Icon(Icons.lock_reset_outlined),
          label: const Text('Password reset options'),
        ),
        const SizedBox(height: 12),
        qcUnavailable(
          'Permanent deletion disabled',
          'Suspension preserves transactions, assignments and audit evidence.',
          Icons.shield_outlined,
        ),
      ],
    ),
  );
}
