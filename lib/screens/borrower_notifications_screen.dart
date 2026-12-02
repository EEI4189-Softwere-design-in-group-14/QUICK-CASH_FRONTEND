import 'package:flutter/material.dart';

import '../core/api_client.dart';

class BorrowerNotificationsScreen extends StatefulWidget {
  final String token;

  const BorrowerNotificationsScreen({super.key, required this.token});

  @override
  State<BorrowerNotificationsScreen> createState() =>
      _BorrowerNotificationsScreenState();
}

class _BorrowerNotificationsScreenState
    extends State<BorrowerNotificationsScreen> {
  static const _green = Color(0xFF087F5B);
  late Future<List<Map<String, dynamic>>> _notifications;
  final Set<int> _marking = {};
  bool _unreadOnly = false;

  @override
  void initState() {
    super.initState();
    _notifications = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final api = ApiClient();
    try {
      final result = await api.request(
        'GET',
        '/notifications/my',
        token: widget.token,
      );
      if (result is! List) {
        throw const ApiException('Unexpected notification response.');
      }
      return result
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } finally {
      api.close();
    }
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    final next = _load();
    setState(() => _notifications = next);
    try {
      await next;
    } catch (_) {
      // FutureBuilder shows the error.
    }
  }

  Future<void> _markAsRead(Map<String, dynamic> item) async {
    final id = item['notificationId'];
    if (id is! int ||
        id <= 0 ||
        item['read'] == true ||
        _marking.contains(id)) {
      return;
    }

    setState(() => _marking.add(id));
    final api = ApiClient();
    try {
      final result = await api.request(
        'PATCH',
        '/notifications/$id/read',
        token: widget.token,
      );
      if (result is! Map || result['read'] != true) {
        throw const ApiException('Read status was not confirmed.');
      }
      if (!mounted) return;
      await _refresh();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not mark as read: $error')),
        );
      }
    } finally {
      api.close();
      if (mounted) setState(() => _marking.remove(id));
    }
  }

  IconData _icon(Object? type) {
    return switch (type) {
      'LOAN_APPROVED' => Icons.check_circle_outline,
      'LOAN_REJECTED' => Icons.cancel_outlined,
      'PAYMENT_RECEIVED' => Icons.payments_outlined,
      'PAYMENT_DUE_REMINDER' => Icons.calendar_month_outlined,
      'PAYMENT_OVERDUE' => Icons.warning_amber_rounded,
      _ => Icons.notifications_outlined,
    };
  }

  Widget _card(Map<String, dynamic> item) {
    final read = item['read'] == true;
    final id = item['notificationId'];
    final busy = id is int && _marking.contains(id);
    final validId = id is int && id > 0;
    final date = (item['createdAt'] ?? '-').toString().replaceFirst('T', ' ');
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: read ? null : const Color(0xFFE4F4EC),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_icon(item['type']), color: _green),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    (item['title'] ?? 'Notification').toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (!read) const Chip(label: Text('Unread')),
              ],
            ),
            const SizedBox(height: 10),
            Text((item['message'] ?? '-').toString()),
            const SizedBox(height: 10),
            Text(
              date,
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
            if (!read) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: !validId || busy ? null : () => _markAsRead(item),
                icon: const Icon(Icons.done),
                label: Text(busy ? 'Updating...' : 'Mark as read'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F6),
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _notifications,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${snapshot.error}', textAlign: TextAlign.center),
                    TextButton(
                      onPressed: _refresh,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }
          final all = snapshot.data ?? <Map<String, dynamic>>[];
          final unread = all.where((item) => item['read'] != true).length;
          final visible = _unreadOnly
              ? all.where((item) => item['read'] != true).toList()
              : all;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text('All (${all.length})'),
                      selected: !_unreadOnly,
                      onSelected: (_) => setState(() => _unreadOnly = false),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text('Unread ($unread)'),
                      selected: _unreadOnly,
                      onSelected: (_) => setState(() => _unreadOnly = true),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: visible.isEmpty ? 1 : visible.length,
                    itemBuilder: (context, index) {
                      if (visible.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(
                            child: Text(
                              _unreadOnly
                                  ? 'No unread notifications.'
                                  : 'No notifications yet.',
                            ),
                          ),
                        );
                      }
                      return _card(visible[index]);
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
