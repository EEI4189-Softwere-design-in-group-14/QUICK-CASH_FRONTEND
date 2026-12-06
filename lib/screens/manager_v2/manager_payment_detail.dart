import 'package:flutter/material.dart';

import 'manager_api.dart';
import 'manager_kit.dart';

class ManagerPaymentDetail extends StatelessWidget {
  final ManagerApi api;
  final Map<String, dynamic> payment;
  const ManagerPaymentDetail({
    super.key,
    required this.api,
    required this.payment,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: managerCanvas,
    appBar: AppBar(title: const Text('Payment & receipt details')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        mTitle(
          mMoney(payment['amount']),
          subtitle: mText(payment, 'paymentCode'),
        ),
        mCard(
          child: Column(
            children: [
              mPair('Loan', mText(payment, 'loanCode')),
              mPair('Collector', mText(payment, 'collector')),
              mPair('Payment date', mDate(payment['paymentDate'])),
              mPair('Status', mText(payment, 'status')),
              mPair('Source', mText(payment, 'source')),
              mPair('Balance before', mMoney(payment['balanceBefore'])),
              mPair('Balance after', mMoney(payment['balanceAfter'])),
            ],
          ),
        ),
        const SizedBox(height: 12),
        mTitle('Receipt record'),
        FutureBuilder<Map<String, dynamic>>(
          future: api.map('/receipts/payment/${payment['paymentId']}'),
          builder: (context, snap) {
            if (!snap.hasData && !snap.hasError) return mWait();
            if (snap.hasError) {
              return mCard(
                child: Text(
                  'Receipt unavailable for this payment: ${snap.error}',
                ),
              );
            }
            final receipt = snap.data!;
            return mCard(
              child: Column(
                children: [
                  for (final entry in receipt.entries)
                    if (!entry.key.toLowerCase().contains('token') &&
                        !entry.key.toLowerCase().contains('password'))
                      mPair(entry.key, entry.value),
                  const SizedBox(height: 8),
                  const Text(
                    'PDF export requires an authenticated binary-download '
                    'client. This UI does not claim the file was downloaded.',
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: null,
                    icon: Icon(Icons.picture_as_pdf_outlined),
                    label: Text('Download PDF (client integration pending)'),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    ),
  );
}
