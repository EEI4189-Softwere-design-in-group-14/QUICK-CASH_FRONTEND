import 'package:flutter/material.dart';

import '../core/api_client.dart';

class OwnerManagerManagementScreen extends StatefulWidget {
  final String token;

  const OwnerManagerManagementScreen({super.key, required this.token});

  @override
  State<OwnerManagerManagementScreen> createState() =>
      _OwnerManagerManagementScreenState();
}

class _OwnerManagerManagementScreenState
    extends State<OwnerManagerManagementScreen> {
  final ApiClient _api = ApiClient();

  late Future<dynamic> _managers;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _managers = _loadManagers();
  }

  Future<dynamic> _loadManagers() {
    return _api.request('GET', '/owner/managers', token: widget.token);
  }

  void _refresh() {
    setState(() {
      _managers = _loadManagers();
    });
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _createManager() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => const _CreateManagerDialog(),
    );

    if (result == null || !mounted) return;

    setState(() => _busy = true);

    try {
      await _api.request(
        'POST',
        '/owner/managers',
        token: widget.token,
        body: result,
      );

      if (!mounted) return;

      _message('Manager account created successfully.');
      _refresh();
    } catch (error) {
      if (!mounted) return;
      _message(error.toString());
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _updateStatus(dynamic managerId, String status) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm Status Change'),
        content: Text('Change manager status to $status?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);

    try {
      await _api.request(
        'PATCH',
        '/owner/managers/$managerId/status',
        token: widget.token,
        body: {'status': status},
      );

      if (!mounted) return;

      _message('Manager status updated successfully.');
      _refresh();
    } catch (error) {
      if (!mounted) return;
      _message(error.toString());
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  void dispose() {
    _api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manager Accounts'),
        actions: [
          IconButton(
            onPressed: _busy ? null : _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _busy ? null : _createManager,
        icon: const Icon(Icons.person_add),
        label: const Text('Add Manager'),
      ),

      body: FutureBuilder<dynamic>(
        future: _managers,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: _refresh,
                child: Text(
                  '${snapshot.error}\nTap to retry',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final data = snapshot.data;

          if (data is! List) {
            return const Center(child: Text('Invalid manager list response.'));
          }

          final managers = data.whereType<Map>().toList();

          if (managers.isEmpty) {
            return const Center(child: Text('No manager accounts found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: managers.length,
            itemBuilder: (context, index) {
              final manager = managers[index];

              final active = manager['status'] == 'ACTIVE';

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${manager['fullName'] ?? '-'}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text('${manager['email'] ?? '-'}'),
                      Text('${manager['phone'] ?? '-'}'),

                      const SizedBox(height: 8),

                      Text(
                        'Status: ${manager['status'] ?? '-'}',
                        style: TextStyle(
                          color: active ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      OutlinedButton(
                        onPressed: _busy || manager['userId'] == null
                            ? null
                            : () => _updateStatus(
                                manager['userId'],
                                active ? 'SUSPENDED' : 'ACTIVE',
                              ),
                        child: Text(active ? 'Deactivate' : 'Activate'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _CreateManagerDialog extends StatefulWidget {
  const _CreateManagerDialog();

  @override
  State<_CreateManagerDialog> createState() => _CreateManagerDialogState();
}

class _CreateManagerDialogState extends State<_CreateManagerDialog> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create Manager Account'),

      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Full Name'),
                validator: (value) {
                  final name = value?.trim() ?? '';

                  if (name.isEmpty || name.length > 100) {
                    return 'Enter a valid name';
                  }

                  return null;
                },
              ),

              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (value) {
                  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                      .hasMatch(value?.trim() ?? '')) {
                    return 'Enter a valid email';
                  }

                  return null;
                },
              ),

              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone Number'),
                validator: (value) {
                  if (!RegExp(r'^(?:\+94|0)\d{9}$')
                      .hasMatch(value?.trim() ?? '')) {
                    return 'Enter a valid Sri Lankan number';
                  }

                  return null;
                },
              ),

              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
                validator: (value) {
                  final length = value?.length ?? 0;

                  if (length < 12 || length > 72) {
                    return 'Use 12–72 characters';
                  }

                  return null;
                },
              ),
            ],
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),

        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;

            Navigator.pop(context, <String, dynamic>{
              'fullName': _name.text.trim(),
              'email': _email.text.trim(),
              'phone': _phone.text.trim(),
              'password': _password.text,
            });
          },
          child: const Text('Create'),
        ),
      ],
    );
  }
}
