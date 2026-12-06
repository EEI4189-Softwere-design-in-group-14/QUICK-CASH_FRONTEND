import 'package:flutter/material.dart';

import 'borrower_api.dart';
import 'borrower_widgets.dart';

/// Contact-update UI. Never changes the real account without an API.
class BorrowerContactPage extends StatefulWidget {
  final BorrowerApi api;
  const BorrowerContactPage({super.key, required this.api});
  @override
  State<BorrowerContactPage> createState() => _BorrowerContactPageState();
}

class _BorrowerContactPageState extends State<BorrowerContactPage> {
  final phone = TextEditingController();
  final address = TextEditingController();
  final occupation = TextEditingController();

  @override
  void dispose() {
    phone.dispose();
    address.dispose();
    occupation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Update contact details')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const BorrowerSection(
            'My contact details',
            subtitle: 'Only your own account information can be changed',
          ),
          BorrowerPanel(
            child: Column(
              children: [
                BorrowerDataRow('Full name', widget.api.session.name),
                BorrowerDataRow('Login email', widget.api.session.email),
                const BorrowerDataRow('NIC', 'Protected / not available'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'New phone number',
              hintText: '07XXXXXXXX',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: address,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'New address',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: occupation,
            decoration: const InputDecoration(
              labelText: 'Occupation (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          const BorrowerFeaturePending(
            heading: 'Changes are not saved yet',
            why: 'Borrower self-profile read/update and secure field verification APIs are not implemented. These form fields are a layout preview, not existing stored values.',
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: null,
            icon: Icon(Icons.save_outlined),
            label: Text('Save contact changes — API required'),
          ),
        ],
      ),
    ),
  );
}
