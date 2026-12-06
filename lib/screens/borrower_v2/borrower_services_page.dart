import 'package:flutter/material.dart';

import 'borrower_api.dart';
import '../login_screen.dart';
import 'borrower_application_page.dart';
import 'borrower_complaint_cases_page.dart';
import 'borrower_contact_page.dart';
import 'borrower_loan_detail_page.dart';
import 'borrower_notification_settings_page.dart';
import 'borrower_pending_cancel_page.dart';
import 'borrower_profile_page.dart';
import 'borrower_schedule_tab.dart';
import 'borrower_security_page.dart';
import 'borrower_support_page.dart';
import 'borrower_terms_page.dart';
import 'borrower_payments_tab.dart';
import 'borrower_widgets.dart';

/// One visible entrypoint to all borrower features, including API-ready forms.
class BorrowerServicesPage extends StatefulWidget {
  final BorrowerApi api;
  const BorrowerServicesPage({super.key, required this.api});
  @override
  State<BorrowerServicesPage> createState() => _BorrowerServicesPageState();
}

class _BorrowerServicesPageState extends State<BorrowerServicesPage> {
  late Future<List<Map<String, dynamic>>> loansFuture;

  @override
  void initState() {
    super.initState();
    loansFuture = widget.api.loans();
  }

  void refresh() => setState(() => loansFuture = widget.api.loans());

  Widget action(String title, String subtitle, IconData icon, Widget page) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: BorrowerPanel(
          padding: EdgeInsets.zero,
          child: ListTile(
            leading: Icon(icon, color: qcGreen),
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(subtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => borrowerOpen(context, page),
          ),
        ),
      );

  Widget tabPage(String title, Widget child) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: ListView(padding: const EdgeInsets.all(16), children: [child]),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Borrower services'),
      actions: [
        IconButton(onPressed: refresh, icon: const Icon(Icons.refresh)),
      ],
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          const BorrowerSection(
            'All borrower features',
            subtitle: 'Live account details and forms ready for future backend integration',
          ),
          const BorrowerPanel(
            child: Row(
              children: [
                Icon(Icons.verified_user_outlined, color: qcGreen, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'A screen being available does not mean an unsupported action is saved. API-only features are clearly marked.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Loans & repayment',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
          ),
          const SizedBox(height: 9),
          BorrowerAsync<List<Map<String, dynamic>>>(
            future: loansFuture,
            builder: (rows) {
              final pending = rows
                  .where((x) => '${x['status']}'.toUpperCase() == 'PENDING')
                  .toList();
              final approved = rows
                  .where((x) => '${x['status']}'.toUpperCase() == 'APPROVED')
                  .toList();
              final blocked = borrowerHasOpenLoan(rows);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!blocked)
                    action(
                      'Apply for loan',
                      'Monthly or daily preference, guarantor and review',
                      Icons.add_circle_outline,
                      BorrowerApplicationPage(api: widget.api),
                    )
                  else
                    const BorrowerPanel(
                      child: Text(
                        'New application unavailable while an existing loan/application is PENDING, APPROVED or ACTIVE.',
                      ),
                    ),
                  action(
                    'My installment schedule',
                    'Next unpaid, overdue, due today and paid amounts',
                    Icons.event_note_outlined,
                    tabPage(
                      'My schedule',
                      BorrowerScheduleTab(api: widget.api),
                    ),
                  ),
                  action(
                    'Payment history & receipts',
                    'Own payments and securely issued receipts',
                    Icons.receipt_long_outlined,
                    tabPage(
                      'My payments',
                      BorrowerPaymentsTab(api: widget.api),
                    ),
                  ),
                  for (final loan in pending)
                    action(
                      'Cancel pending application · ${borrowerLabel(loan['loanCode'])}',
                      'Reason form — API required before submission',
                      Icons.cancel_outlined,
                      BorrowerPendingCancelPage(api: widget.api, loan: loan),
                    ),
                  for (final loan in approved)
                    action(
                      'Review final terms · ${borrowerLabel(loan['loanCode'])}',
                      'Read approved terms; acceptance API pending',
                      Icons.fact_check_outlined,
                      BorrowerTermsPage(api: widget.api, loan: loan),
                    ),
                  for (final loan in rows)
                    if (borrowerLoanId(loan) != null)
                      action(
                        'Loan details · ${borrowerLabel(loan['loanCode'])}',
                        'Balance, history and remaining schedule',
                        Icons.account_balance_wallet_outlined,
                        BorrowerLoanDetailPage(
                          api: widget.api,
                          loanId: borrowerLoanId(loan)!,
                        ),
                      ),
                  if (pending.isEmpty)
                    const BorrowerPanel(
                      child: Text(
                        'Pending cancellation: no pending application to cancel. Form becomes available when a PENDING request exists.',
                      ),
                    ),
                  if (approved.isEmpty)
                    const BorrowerPanel(
                      child: Text(
                        'Final terms: no APPROVED loan to review. This feature appears here as soon as an approved loan is available.',
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'Support, identity & alerts',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
          ),
          const SizedBox(height: 9),
          action(
            'Complaints & support',
            'Incorrect payments, staff conduct and evidence',
            Icons.support_agent_outlined,
            BorrowerSupportPage(api: widget.api),
          ),
          action(
            'My complaint cases',
            'Open, investigating, resolved and closed cases — API ready',
            Icons.assignment_turned_in_outlined,
            BorrowerComplaintCasesPage(api: widget.api),
          ),
          action(
            'My profile',
            'Own account and secure identity',
            Icons.person_outline,
            BorrowerProfilePage(
              api: widget.api,
              onSignOut: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
                (route) => false,
              ),
            ),
          ),
          action(
            'Profile security',
            'Password change and current-password form',
            Icons.lock_outline,
            BorrowerSecurityPage(api: widget.api),
          ),
          action(
            'Update contact information',
            'Phone, address and occupation form',
            Icons.edit_outlined,
            BorrowerContactPage(api: widget.api),
          ),
          action(
            'Notification settings',
            'Loan decisions, due reminders, receipts and SMS',
            Icons.notifications_active_outlined,
            const BorrowerNotificationSettingsPage(),
          ),
        ],
      ),
    ),
  );
}
