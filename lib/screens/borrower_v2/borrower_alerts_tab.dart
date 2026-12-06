import 'package:flutter/material.dart';

import 'borrower_api.dart';
import 'borrower_notification_settings_page.dart';
import 'borrower_widgets.dart';

class BorrowerAlertsTab extends StatefulWidget {
  final BorrowerApi api;
  const BorrowerAlertsTab({super.key, required this.api});
  @override
  State<BorrowerAlertsTab> createState() => _BorrowerAlertsTabState();
}

class _BorrowerAlertsTabState extends State<BorrowerAlertsTab> {
  late Future<List<Map<String, dynamic>>> future;
  bool busy = false;
  @override
  void initState() {
    super.initState();
    reload();
  }

  void reload() {
    future = widget.api.notifications();
  }

  void refresh() => setState(reload);

  Future<void> mark(int id) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await widget.api.markRead(id);
      if (mounted) refresh();
    } catch (e) {
      if (mounted) borrowerMessage(context, '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> markAll(List<Map<String, dynamic>> rows) async {
    if (busy) return;
    setState(() => busy = true);
    var failed = 0;
    try {
      for (final n in rows.where((x) => x['read'] != true)) {
        final id = int.tryParse('${n['notificationId'] ?? ''}');
        if (id == null) continue;
        try {
          await widget.api.markRead(id);
        } catch (_) {
          failed++;
        }
      }
      if (mounted) {
        refresh();
        borrowerMessage(
          context,
          failed == 0
              ? 'Unread notifications updated.'
              : '$failed notification(s) could not be updated.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const BorrowerSection(
        'Notifications',
        subtitle: 'Loan decisions, receipt updates and due reminders',
      ),
      BorrowerAsync<List<Map<String, dynamic>>>(
        future: future,
        builder: (rows) {
          final unread = rows.where((n) => n['read'] != true).length;
          return Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$unread unread',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  TextButton(
                    onPressed: busy || unread == 0 ? null : () => markAll(rows),
                    child: const Text('Mark all as read'),
                  ),
                  IconButton(
                    onPressed: refresh,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
              if (rows.isEmpty)
                const BorrowerPanel(child: Text('No notifications yet.')),
              BorrowerPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Notification preferences',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Configure the future loan, receipt, due reminder and SMS alert settings UI.',
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => borrowerOpen(
                        context,
                        const BorrowerNotificationSettingsPage(),
                      ),
                      icon: const Icon(Icons.settings_outlined),
                      label: const Text('Open notification settings'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 9),
              for (final n in rows)
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: BorrowerPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              n['read'] == true
                                  ? Icons.mark_email_read_outlined
                                  : Icons.notifications_active_outlined,
                              color: n['read'] == true ? Colors.grey : qcGreen,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                borrowerLabel(n['title'], 'Notification'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (n['read'] != true) const BorrowerTag('UNREAD'),
                          ],
                        ),
                        const SizedBox(height: 7),
                        Text(
                          borrowerLabel(n['message']),
                          style: const TextStyle(height: 1.4),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          borrowerDate(n['createdAt']),
                          style: const TextStyle(
                            color: Color(0xFF506660),
                            fontSize: 12,
                          ),
                        ),
                        if (n['read'] != true && n['notificationId'] != null)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: busy
                                  ? null
                                  : () {
                                      final id = int.tryParse(
                                        '${n['notificationId']}',
                                      );
                                      if (id != null) mark(id);
                                    },
                              icon: const Icon(Icons.done),
                              label: const Text('Mark as read'),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}
