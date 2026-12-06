import 'package:flutter/material.dart';

import 'admin_widgets.dart';

/// Design-ready screen only. The current server does not have OWNER collector creation.
class AdminCreateCollectorPage extends StatefulWidget {
  const AdminCreateCollectorPage({super.key});

  @override
  State<AdminCreateCollectorPage> createState() =>
      _AdminCreateCollectorPageState();
}

class _AdminCreateCollectorPageState extends State<AdminCreateCollectorPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: qcBackground,
    appBar: AppBar(title: const Text('New collector')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        qcPageTitle('Create collector account', 'OWNER-only staff onboarding'),
        qcCard(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Collector details',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email address',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Mobile number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 12),
              qcDataRow('Requested role', 'COLLECTOR'),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: null,
                icon: Icon(Icons.person_add_outlined),
                label: Text('Create collector — API required'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        qcUnavailable(
          'Not submitted or saved',
          'The current backend has no OWNER collector-creation endpoint. This is a form preview only. '
              'Collector permissions must be granted on the server, not from a public registration body.',
          Icons.shield_outlined,
        ),
      ],
    ),
  );
}
