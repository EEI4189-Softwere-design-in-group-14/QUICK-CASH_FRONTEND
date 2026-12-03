import 'package:flutter/material.dart';

import '../core/api_client.dart';

class ManagerSmsNotificationsScreen extends StatefulWidget {
  final String token;

  const ManagerSmsNotificationsScreen({super.key, required this.token});

  @override
  State<ManagerSmsNotificationsScreen> createState() =>
      _ManagerSmsNotificationsScreenState();
}

class _ManagerSmsNotificationsScreenState
    extends State<ManagerSmsNotificationsScreen> {
  static const primaryGreen = Color(0xFF087F5B);

  final List<String> _statuses = [
    'ALL',
    'PENDING',
    'PROCESSING',
    'SENT',
    'FAILED',
  ];

  String _status = 'ALL';
  int _page = 0;

  late Future<Map<String, dynamic>> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = _loadNotifications();
  }

  Future<Map<String, dynamic>> _loadNotifications() async {
    final api = ApiClient();

    try {
      final query = {
        'page': '$_page',
        'size': '20',
        if (_status != 'ALL') 'status': _status,
      };

      final path = Uri(
        path: '/manager/sms-notifications',
        queryParameters: query,
      ).toString();

      final response = await api.request('GET', path, token: widget.token);

      if (response is! Map || response['content'] is! List) {
        throw const ApiException('Unexpected SMS notification response.');
      }

      return Map<String, dynamic>.from(response);
    } finally {
      api.close();
    }
  }

  void _refresh() {
    setState(() {
      _notifications = _loadNotifications();
    });
  }

  void _changeStatus(String status) {
    setState(() {
      _status = status;
      _page = 0;
      _notifications = _loadNotifications();
    });
  }

  void _changePage(int page) {
    setState(() {
      _page = page;
      _notifications = _loadNotifications();
    });
  }

  String _date(dynamic value) {
    if (value == null) return '-';

    return value.toString().replaceFirst('T', ' ');
  }

  String _money(dynamic value) {
    final amount = num.tryParse('$value');

    return amount == null ? 'LKR -' : 'LKR ${amount.toStringAsFixed(2)}';
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'SENT':
        return Colors.green;
      case 'FAILED':
        return Colors.red;
      case 'PENDING':
        return Colors.orange;
      case 'PROCESSING':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Widget _detail(String title, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(title, style: const TextStyle(color: Colors.black54)),
          ),
          Expanded(
            child: Text(
              '${value ?? '-'}',
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _notificationCard(Map item) {
    final status = '${item['status'] ?? 'UNKNOWN'}';
    final color = _statusColor(status);
    final error = '${item['lastError'] ?? ''}';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.sms_outlined, color: primaryGreen),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'SMS #${item['smsId'] ?? '-'}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Chip(
                  label: Text(status, style: TextStyle(color: color)),
                  backgroundColor: color.withValues(alpha: 0.1),
                  side: BorderSide.none,
                ),
              ],
            ),

            const Divider(),

            _detail('Payment Code', item['paymentCode']),
            _detail('Loan Code', item['loanCode']),
            _detail('Amount', _money(item['paymentAmount'])),
            _detail('Attempts', item['attemptCount']),
            _detail('Created', _date(item['createdAt'])),
            _detail('Processing Started', _date(item['processingStartedAt'])),
            _detail('Sent At', _date(item['sentAt'])),

            if (error.isNotEmpty) ...[
              const Divider(),
              const Text(
                'Last Error',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(error, style: const TextStyle(color: Colors.red)),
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
        title: const Text('SMS Notifications'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              color: primaryGreen,
              child: const Padding(
                padding: EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SMS Notification Monitor',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Monitor payment SMS delivery status.',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              children: _statuses.map((status) {
                return ChoiceChip(
                  label: Text(status),
                  selected: _status == status,
                  onSelected: (_) => _changeStatus(status),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 12),

          Expanded(
            child: FutureBuilder<Map<String, dynamic>>(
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
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 48,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                          TextButton(
                            onPressed: _refresh,
                            child: const Text('Try Again'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final data = snapshot.data!;

                final items = (data['content'] as List)
                    .whereType<Map>()
                    .toList();

                final metadata = data['page'] is Map
                    ? data['page'] as Map
                    : data;

                final totalPages =
                    int.tryParse('${metadata['totalPages']}') ?? 0;

                final totalElements = metadata['totalElements'] ?? items.length;

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        'Records: $totalElements',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),

                    Expanded(
                      child: items.isEmpty
                          ? const Center(
                              child: Text('No SMS notifications found.'),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: items.length,
                              itemBuilder: (context, index) {
                                return _notificationCard(items[index]);
                              },
                            ),
                    ),

                    if (totalPages > 1)
                      SafeArea(
                        top: false,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              tooltip: 'Previous page',
                              onPressed: _page > 0
                                  ? () => _changePage(_page - 1)
                                  : null,
                              icon: const Icon(Icons.chevron_left),
                            ),
                            Text('Page ${_page + 1} of $totalPages'),
                            IconButton(
                              tooltip: 'Next page',
                              onPressed: _page + 1 < totalPages
                                  ? () => _changePage(_page + 1)
                                  : null,
                              icon: const Icon(Icons.chevron_right),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
