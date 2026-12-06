import 'package:flutter/material.dart';

import 'borrower_widgets.dart';

/// Local UI preview only. No preferences are written or used to schedule alerts.
class BorrowerNotificationSettingsPage extends StatefulWidget {
  const BorrowerNotificationSettingsPage({super.key});
  @override
  State<BorrowerNotificationSettingsPage> createState() =>
      _BorrowerNotificationSettingsPageState();
}

class _BorrowerNotificationSettingsPageState
    extends State<BorrowerNotificationSettingsPage> {
  bool loanUpdates = true;
  bool paymentReminders = true;
  bool receipts = true;
  bool smsAlerts = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Notification settings')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const BorrowerSection(
          'Alert preferences',
          subtitle: 'Preview preferences for your borrower account',
        ),
        BorrowerPanel(
          child: Column(
            children: [
              SwitchListTile.adaptive(
                value: loanUpdates,
                title: const Text('Loan application decisions'),
                subtitle: const Text('Approval, rejection and disbursement'),
                onChanged: (v) => setState(() => loanUpdates = v),
              ),
              const Divider(),
              SwitchListTile.adaptive(
                value: paymentReminders,
                title: const Text('Repayment reminders'),
                subtitle: const Text('Upcoming, due and overdue installments'),
                onChanged: (v) => setState(() => paymentReminders = v),
              ),
              const Divider(),
              SwitchListTile.adaptive(
                value: receipts,
                title: const Text('Payment notifications'),
                subtitle: const Text(
                  'Collector-recorded payments and receipts',
                ),
                onChanged: (v) => setState(() => receipts = v),
              ),
              const Divider(),
              SwitchListTile.adaptive(
                value: smsAlerts,
                title: const Text('SMS alerts'),
                subtitle: const Text(
                  'Requires a supported phone and SMS settings API',
                ),
                onChanged: (v) => setState(() => smsAlerts = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const BorrowerFeaturePending(
          heading: 'Local preview only',
          why: 'These switches change the appearance of this screen only. They do not change server-side reminders, SMS dispatch or saved notification preferences.',
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: null,
          icon: Icon(Icons.save_outlined),
          label: Text('Save alert preferences — API required'),
        ),
      ],
    ),
  );
}
