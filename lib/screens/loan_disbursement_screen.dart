import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/api_client.dart';

class LoanDisbursementScreen extends StatefulWidget {
  final String token;
  final int loanId;
  final String loanCode;
  final String? borrowerCode;
  final num? approvedAmount;

  const LoanDisbursementScreen({
    super.key,
    required this.token,
    required this.loanId,
    required this.loanCode,
    this.borrowerCode,
    this.approvedAmount,
  });

  @override
  State<LoanDisbursementScreen> createState() => _LoanDisbursementScreenState();
}

class _LoanDisbursementScreenState extends State<LoanDisbursementScreen> {
  final TextEditingController _otpController = TextEditingController();

  bool _loading = false;
  bool _completed = false;
  int? _disbursementId;
  String? _message;
  String? _error;
  String? _expiresAt;
  num? _confirmedAmount;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _generateOtp() async {
    if (_loading || _completed) return;
    _otpController.clear();
    setState(() {
      _loading = true;
      _error = null;
      _message = null;
      _disbursementId = null;
      _expiresAt = null;
    });

    final api = ApiClient();

    try {
      final result = await api.request(
        'POST',
        '/manager/disbursements/loan/${widget.loanId}/otp',
        token: widget.token,
      );

      if (result is! Map || result['disbursementId'] is! num) {
        throw const ApiException('Invalid OTP response');
      }

      if (!mounted) return;

      setState(() {
        _disbursementId = (result['disbursementId'] as num).toInt();
        _message = (result['message'] ?? 'OTP generated successfully.')
            .toString();
        _expiresAt = result['expiresAt']?.toString().replaceFirst('T', ' ');
      });
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString());
      }
    } finally {
      api.close();
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _confirmDisbursement() async {
    if (_loading || _completed) return;
    final otp = _otpController.text.trim();

    if (!RegExp(r'^\d{6}$').hasMatch(otp)) {
      setState(() {
        _error = 'Please enter a valid 6-digit OTP.';
      });
      return;
    }

    if (_disbursementId == null) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    final api = ApiClient();

    try {
      final result = await api.request(
        'POST',
        '/manager/disbursements/$_disbursementId/confirm',
        token: widget.token,
        body: {'otp': otp},
      );

      if (result is! Map || result['status'] != 'COMPLETED') {
        throw const ApiException('Disbursement was not confirmed.');
      }

      if (!mounted) return;

      setState(() {
        _completed = true;
        _confirmedAmount = num.tryParse('${result['amount']}');
        _expiresAt = null;
        _message = 'Loan disbursed successfully!';
      });
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString());
      }
    } finally {
      api.close();
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Loan Disbursement')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.account_balance_wallet,
                      size: 55,
                      color: Color(0xFF087F5B),
                    ),
                    const SizedBox(height: 16),

                    const Text(
                      'Loan Disbursement Verification',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text('Loan: ${widget.loanCode}'),
                    Text('Loan ID: ${widget.loanId}'),
                    if (widget.borrowerCode != null)
                      Text('Borrower: ${widget.borrowerCode}'),
                    if (widget.approvedAmount != null)
                      Text(
                        'Approved amount: LKR ${widget.approvedAmount!.toStringAsFixed(2)}',
                      ),
                    if (_completed && _confirmedAmount != null)
                      Text(
                        'Disbursed amount: LKR ${_confirmedAmount!.toStringAsFixed(2)}',
                      ),

                    const SizedBox(height: 20),

                    if (!_completed) ...[
                      ElevatedButton(
                        onPressed: _loading ? null : _generateOtp,
                        child: Text(
                          _disbursementId == null
                              ? 'Generate OTP'
                              : 'Request New OTP',
                        ),
                      ),

                      const SizedBox(height: 20),

                      if (_expiresAt != null) ...[
                        Text('OTP expires at: $_expiresAt (server time)'),
                        const SizedBox(height: 12),
                      ],
                      TextField(
                        controller: _otpController,
                        enabled: !_loading && _disbursementId != null,
                        obscureText: true,
                        onChanged: (_) => setState(() => _error = null),
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Enter 6-digit OTP',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                      ),

                      ElevatedButton(
                        onPressed:
                            _loading ||
                                _disbursementId == null ||
                                !RegExp(r'^\d{6}$')
                                    .hasMatch(_otpController.text.trim())
                            ? null
                            : _confirmDisbursement,
                        child: const Text('Confirm Disbursement'),
                      ),
                    ],

                    if (_completed)
                      FilledButton.icon(
                        onPressed: () => Navigator.pop(context, true),
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Done'),
                      ),

                    if (_loading)
                      const Center(child: CircularProgressIndicator()),

                    if (_message != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Text(
                          _message!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.green),
                        ),
                      ),

                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
