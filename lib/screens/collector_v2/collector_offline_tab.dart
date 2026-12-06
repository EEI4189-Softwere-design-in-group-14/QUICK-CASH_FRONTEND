import 'package:flutter/material.dart';

import 'collector_widgets.dart';

/// This branch does not currently include SQLite persistence. A truthful,
/// disabled queue is safer than implying a payment is accepted or queued.
class CollectorOfflineTab extends StatelessWidget {
  final VoidCallback onReceipts;
  const CollectorOfflineTab({super.key, required this.onReceipts});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CollectorStyle.heading(
        'Offline payment safety',
        'Never treat an unsynced payment as accepted',
      ),
      const SizedBox(height: 14),
      CollectorStyle.card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              color: CollectorStyle.green,
              size: 38,
            ),
            const SizedBox(height: 10),
            const Text(
              'Offline queue is not enabled in this build',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            const SizedBox(height: 8),
            const Text(
              'The backend supports POST /collector/payments/sync, '
              'but this Flutter branch has no verified SQLite queue. '
              'Payments cannot be safely queued or synchronized from this '
              'screen until device storage, unique transaction IDs and sync '
              'recovery are implemented and tested.',
            ),
            const SizedBox(height: 15),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.info_outline, color: Colors.deepOrange),
              title: Text('Pending is not accepted'),
              subtitle: Text(
                'Never issue a final receipt for a device-only payment.',
              ),
            ),
            const SizedBox(height: 5),
            FilledButton.icon(
              onPressed: null,
              icon: Icon(Icons.sync_disabled),
              label: Text('Sync pending payments — not available'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      CollectorStyle.action(
        'Find a server-confirmed receipt',
        'Receipts only for payments accepted by the server',
        Icons.receipt_long_outlined,
        onReceipts,
      ),
    ],
  );
}
