import 'package:flutter/material.dart';

import 'borrower_api.dart';
import 'borrower_widgets.dart';

/// Fully designed security form. No password is transmitted or persisted until
/// a verified authenticated change-password endpoint is implemented.
class BorrowerSecurityPage extends StatefulWidget {
  final BorrowerApi api;
  const BorrowerSecurityPage({super.key, required this.api});
  @override
  State<BorrowerSecurityPage> createState() => _BorrowerSecurityPageState();
}

class _BorrowerSecurityPageState extends State<BorrowerSecurityPage> {
  final current = TextEditingController();
  final next = TextEditingController();
  final confirm = TextEditingController();
  bool visible = false;

  @override
  void dispose() {
    current.dispose();
    next.dispose();
    confirm.dispose();
    super.dispose();
  }

  Widget passwordField(String label, TextEditingController controller) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: controller,
          obscureText: !visible,
          enableSuggestions: false,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.lock_outline),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Profile security')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const BorrowerSection(
            'Profile Security & Identity',
            subtitle: 'Protect your own borrower account',
          ),
          BorrowerPanel(
            child: Column(
              children: [
                BorrowerDataRow('Name', widget.api.session.name),
                BorrowerDataRow('Email', widget.api.session.email),
                const BorrowerDataRow('Account role', 'BORROWER'),
                const Divider(),
                const Text(
                  'NIC and identity information must remain protected. Only a secure borrower-owned profile API may return masked identity details.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const BorrowerSection(
            'Change your password',
            subtitle: 'Form preview — backend validation is required',
          ),
          passwordField('Current password', current),
          passwordField('New password', next),
          passwordField('Confirm new password', confirm),
          SwitchListTile.adaptive(
            title: const Text('Show passwords while editing'),
            value: visible,
            onChanged: (v) => setState(() => visible = v),
          ),
          const BorrowerFeaturePending(
            heading: 'Secure password update is not connected yet',
            why: 'A verified authenticated password-change endpoint, current-password check and server-side password rules are required. This form never sends or saves the entered passwords.',
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: null,
            icon: Icon(Icons.lock_reset),
            label: Text('Change password — API required'),
          ),
        ],
      ),
    ),
  );
}
