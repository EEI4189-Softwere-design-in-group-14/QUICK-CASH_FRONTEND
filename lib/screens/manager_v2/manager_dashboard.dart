import 'package:flutter/material.dart';

import '../manager_review_screen.dart';
import 'manager_api.dart';
import 'manager_kit.dart';
import 'manager_ready_disburse_page.dart';
import 'manager_overdue_page.dart';

/// A focused dashboard. KYC, fake demo records, and staff account administration
/// are intentionally excluded per the approved QuickCash scope.
class ManagerDashboard extends StatefulWidget {
  final ManagerApi api;
  final String name;
  final void Function(int tab) goToTab;
  const ManagerDashboard({
    super.key,
    required this.api,
    required this.name,
    required this.goToTab,
  });

  @override
  State<ManagerDashboard> createState() => _ManagerDashboardState();
}

class _ManagerDashboardState extends State<ManagerDashboard> {
  late Future<Map<String, dynamic>> data;

  @override
  void initState() {
    super.initState();
    data = widget.api.map('/manager/dashboard');
  }

  void reload() => setState(() {
    data = widget.api.map('/manager/dashboard');
  });

  Widget metric(String label, Object? value) => mCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          '${value ?? '—'}',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
      ],
    ),
  );

  Widget quick(String label, String subtitle, IconData icon, VoidCallback go) =>
      mCard(
        child: InkWell(
          onTap: go,
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: managerMint,
                child: Icon(icon, color: managerGreen),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
    future: data,
    builder: (context, snapshot) {
      if (!snapshot.hasData && !snapshot.hasError) return mWait();
      if (snapshot.hasError) return mFailure(snapshot.error!, reload);
      final d = snapshot.data!;
      return ListView(
        padding: const EdgeInsets.all(15),
        children: [
          mTitle(
            'Hello, ${widget.name}',
            subtitle: 'Manager overview · Live data',
          ),
          Container(
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              color: managerGreen,
              borderRadius: BorderRadius.circular(17),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Outstanding portfolio',
                  style: TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  mMoney(d['totalOutstanding']),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Divider(color: Colors.white30),
                Text(
                  'Collected: ${mMoney(d['totalCollected'])}',
                  style: const TextStyle(color: Colors.white),
                ),
                Text(
                  'Disbursed: ${mMoney(d['totalDisbursed'])}',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 1.7,
            shrinkWrap: true,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              metric('Borrowers', d['totalBorrowers']),
              metric('Total loans', d['totalLoans']),
              metric('Active loans', d['activeLoans']),
              metric('Pending borrowers', d['pendingBorrowers']),
              metric('Pending loans', d['pendingLoans']),
              metric('Completed loans', d['completedLoans']),
            ],
          ),
          const SizedBox(height: 16),
          mTitle(
            'Manager tasks',
            subtitle: 'Choose a person or loan, not a numeric ID',
          ),
          quick(
            'Borrowers',
            'Search by name, phone, NIC',
            Icons.people_outline,
            () => widget.goToTab(1),
          ),
          quick(
            'Review borrowers',
            'Approve or reject accounts; KYC postponed',
            Icons.verified_user_outlined,
            () => mOpen(
              context,
              ManagerReviewScreen(
                token: widget.api.token,
                type: ReviewType.borrowers,
              ),
            ),
          ),
          quick(
            'Review loans',
            'Daily or monthly repayment terms',
            Icons.fact_check_outlined,
            () => widget.goToTab(2),
          ),
          quick(
            'Ready to disburse',
            'Select approved borrower, then OTP',
            Icons.lock_outline,
            () => mOpen(context, ManagerReadyDisbursePage(api: widget.api)),
          ),
          quick(
            'Assign collectors',
            'Assign and reassign active loans',
            Icons.assignment_ind_outlined,
            () => widget.goToTab(3),
          ),
          quick(
            'Overdue installments',
            'Aging and next unpaid amounts',
            Icons.schedule_outlined,
            () => mOpen(context, ManagerOverduePage(api: widget.api)),
          ),
          quick(
            'Reports & reconciliation',
            'Collections, SMS and bank deposits',
            Icons.bar_chart_outlined,
            () => widget.goToTab(4),
          ),
        ],
      );
    },
  );
}
