import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:printing/printing.dart';

import '../../core/api_client.dart';
import 'borrower_api.dart';
import 'borrower_widgets.dart';

/// Retrieves only server-confirmed and ownership-checked receipts.
class BorrowerReceiptPage extends StatefulWidget {
  final BorrowerApi api;
  final Map<String, dynamic> payment;
  const BorrowerReceiptPage({
    super.key,
    required this.api,
    required this.payment,
  });
  @override
  State<BorrowerReceiptPage> createState() => _BorrowerReceiptPageState();
}

class _BorrowerReceiptPageState extends State<BorrowerReceiptPage> {
  late final int? paymentId = int.tryParse(
    '${widget.payment['paymentId'] ?? ''}',
  );
  late final Future<Map<String, dynamic>>? future = paymentId == null
      ? null
      : widget.api.receiptByPayment(paymentId!);
  bool busy = false;

  Future<Uint8List> pdfBytes() async {
    final id = paymentId;
    if (id == null ||
        '${widget.payment['status']}'.toUpperCase() != 'ACCEPTED') {
      throw const ApiException(
        'A server-accepted payment is required for a PDF receipt.',
      );
    }
    final url = Uri.parse('${ApiClient.baseUrl}/borrower/payments/$id/receipt');
    final client = http.Client();
    try {
      final response = await client
          .get(
            url,
            headers: {'Authorization': 'Bearer ${widget.api.session.token}'},
          )
          .timeout(const Duration(seconds: 25));
      if (response.statusCode != 200 ||
          !response.headers['content-type'].toString().contains(
            'application/pdf',
          )) {
        throw ApiException(
          'PDF receipt unavailable (HTTP ${response.statusCode}).',
        );
      }
      return response.bodyBytes;
    } finally {
      client.close();
    }
  }

  Future<void> openPdf({required bool share}) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final bytes = await pdfBytes();
      if (share) {
        await Printing.sharePdf(
          bytes: bytes,
          filename: 'QuickCash_receipt_$paymentId.pdf',
        );
      } else {
        await Printing.layoutPdf(
          onLayout: (_) async => bytes,
          name: 'QuickCash receipt $paymentId',
        );
      }
    } catch (e) {
      if (mounted) borrowerMessage(context, '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Payment receipt')),
    body: ListView(
      padding: const EdgeInsets.all(17),
      children: [
        const BorrowerSection(
          'Confirmed payment',
          subtitle: 'Issued receipts only; no sample data',
        ),
        if (future == null)
          const BorrowerPanel(
            child: Text('The selected payment has no valid reference.'),
          )
        else
          BorrowerAsync<Map<String, dynamic>>(
            future: future!,
            builder: (receipt) => BorrowerPanel(
              child: Column(
                children: [
                  const Icon(Icons.verified_outlined, color: qcGreen, size: 39),
                  const SizedBox(height: 9),
                  BorrowerTag('${widget.payment['status'] ?? 'UNKNOWN'}'),
                  const SizedBox(height: 9),
                  BorrowerDataRow(
                    'Receipt number',
                    borrowerLabel(receipt['receiptNumber']),
                  ),
                  BorrowerDataRow(
                    'Borrower',
                    borrowerLabel(receipt['borrowerName']),
                  ),
                  BorrowerDataRow('Loan', borrowerLabel(receipt['loanCode'])),
                  BorrowerDataRow(
                    'Payment reference',
                    borrowerLabel(receipt['paymentCode']),
                  ),
                  BorrowerDataRow(
                    'Collected by',
                    borrowerLabel(receipt['collectorName']),
                  ),
                  BorrowerDataRow('Date', borrowerDate(receipt['paymentDate'])),
                  BorrowerDataRow(
                    'Amount received',
                    borrowerMoney(receipt['amount']),
                  ),
                  BorrowerDataRow(
                    'Balance after',
                    borrowerMoney(receipt['balanceAfter']),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 11),
        FilledButton.icon(
          onPressed: busy || future == null
              ? null
              : () => openPdf(share: false),
          icon: const Icon(Icons.picture_as_pdf),
          label: Text(busy ? 'Opening receipt...' : 'Preview / print PDF'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: busy || future == null ? null : () => openPdf(share: true),
          icon: const Icon(Icons.share),
          label: const Text('Share / save PDF'),
        ),
        const SizedBox(height: 12),
        const Text(
          'Receipts are issued for server-confirmed payments recorded by authorized collectors.',
          style: TextStyle(color: Color(0xFF506660)),
        ),
      ],
    ),
  );
}
