import 'package:flutter/material.dart';

import 'manager_api.dart';
import 'manager_kit.dart';
import 'manager_collectors_page.dart';

class ManagerAssignTab extends StatefulWidget {
  final ManagerApi api;
  const ManagerAssignTab({super.key, required this.api});
  @override
  State<ManagerAssignTab> createState() => _ManagerAssignTabState();
}

class _ManagerAssignTabState extends State<ManagerAssignTab> {
  final search = TextEditingController();
  late Future<List<Map<String, dynamic>>> active;
  late Future<List<Map<String, dynamic>>> borrowers;
  late Future<List<Map<String, dynamic>>> collectors;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void load() {
    active = widget.api.list('/manager/reports/active-loans');
    borrowers = widget.api.list('/manager/borrowers');
    collectors = widget.api.list('/manager/collectors/available');
  }

  void reload() => setState(load);

  Future<void> assign(
    Map<String, dynamic> loan,
    Map<String, dynamic>? borrower,
    List<Map<String, dynamic>> staff,
  ) async {
    if (busy) return;
    if (staff.isEmpty) {
      mToast(context, 'No active collector available.');
      return;
    }
    final loanId = int.tryParse('${loan['loanId']}');
    if (loanId == null) {
      mToast(context, 'Loan ID missing in response.');
      return;
    }

    // Resolve the CURRENT assignment for this exact loan, not just a borrower's
    // primary loan. This prevents wrong reassignment labels for repeat loans.
    String current = 'Not assigned';
    if (borrower?['borrowerId'] != null) {
      try {
        final loans = await widget.api.list(
          '/manager/borrowers/${borrower!['borrowerId']}/loans',
        );
        for (final record in loans) {
          if ('${record['loanId']}' == '$loanId') {
            current = mText(record, 'assignedCollectorName', 'Not assigned');
            break;
          }
        }
      } catch (e) {
        if (mounted) mToast(context, 'Could not read existing assignment: $e');
        return;
      }
    }
    if (!mounted) return;
    int? selected;
    final pick = await showDialog<int>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (dialog, update) => AlertDialog(
          title: const Text('Assign field collector'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${borrower?['fullName'] ?? mText(loan, 'loanCode')}\n'
                'Loan: ${mText(loan, 'loanCode')}\nCurrent collector: $current',
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Choose active collector',
                  border: OutlineInputBorder(),
                ),
                items: staff
                    .map(
                      (c) => DropdownMenuItem<int>(
                        value: int.tryParse('${c['userId']}'),
                        child: Text(mText(c, 'fullName')),
                      ),
                    )
                    .toList(),
                onChanged: (id) => update(() {
                  selected = id;
                }),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: selected == null
                  ? null
                  : () => Navigator.pop(dialog, selected),
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
    if (pick == null || !mounted) return;
    final selectedName = staff
        .where((c) => '${c['userId']}' == '$pick')
        .map((c) => mText(c, 'fullName'))
        .first;
    if (!await mConfirm(
      context,
      'Confirm collector assignment',
      'Borrower: ${borrower?['fullName'] ?? '—'}\n'
          'Loan: ${mText(loan, 'loanCode')}\n'
          'Old: $current\nNew: $selectedName\n\n'
          'Changing assignments changes collector access and is audited.',
    )) {
      return;
    }
    if (!mounted) return;
    setState(() {
      busy = true;
    });
    try {
      await widget.api.put('/manager/collector-assignments/loans/$loanId', {
        'collectorUserId': pick,
      });
      if (!mounted) return;
      mToast(context, 'Collector assignment saved.');
      reload();
    } catch (e) {
      if (mounted) mToast(context, 'Assignment failed: $e');
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(15),
    children: [
      mTitle(
        'Assign collectors',
        subtitle: 'Assign or reassign ACTIVE loans by borrower name',
      ),
      OutlinedButton.icon(
        icon: const Icon(Icons.groups_2_outlined),
        label: const Text('Collector directory & daily performance'),
        onPressed: () => mOpen(context, ManagerCollectorsPage(api: widget.api)),
      ),
      const SizedBox(height: 11),
      TextField(
        controller: search,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: 'Search borrower, NIC, phone, loan code',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      const SizedBox(height: 11),
      FutureBuilder<List<dynamic>>(
        future: Future.wait<dynamic>([active, borrowers, collectors]),
        builder: (context, snap) {
          if (!snap.hasData && !snap.hasError) return mWait();
          if (snap.hasError) return mFailure(snap.error!, reload);
          final loans = snap.data![0] as List<Map<String, dynamic>>;
          final people = snap.data![1] as List<Map<String, dynamic>>;
          final staff = snap.data![2] as List<Map<String, dynamic>>;
          Map<String, dynamic>? forLoan(Map<String, dynamic> loan) {
            for (final p in people) {
              if ('${loan['borrowerId']}' == '${p['borrowerId']}') return p;
            }
            return null;
          }

          final q = search.text.trim().toLowerCase();
          final visible = loans.where((loan) {
            final p = forLoan(loan);
            return '$loan ${p?['fullName']} ${p?['nic']} ${p?['phone']}'
                .toLowerCase()
                .contains(q);
          }).toList();
          if (visible.isEmpty) return mEmpty('No matching active loans.');
          return Column(
            children: visible.map((loan) {
              final p = forLoan(loan);
              final name =
                  p?['fullName']?.toString() ??
                  mText(loan, 'borrowerCode', 'Borrower');
              final current =
                  p?['activeLoanId']?.toString() == '${loan['loanId']}'
                  ? mText(p!, 'assignedCollectorName', 'Not assigned')
                  : 'Open to view current assignment';
              return mCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '${mText(loan, 'loanCode')} · NIC ${mMask('${p?['nic'] ?? ''}')} '
                      '· Phone ${mMask('${p?['phone'] ?? ''}')}',
                    ),
                    mPair('Outstanding', mMoney(loan['outstandingBalance'])),
                    mPair('Collector', current),
                    FilledButton.icon(
                      onPressed: busy ? null : () => assign(loan, p, staff),
                      icon: const Icon(Icons.person_add_alt_1_outlined),
                      label: const Text('Choose / change collector'),
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    ],
  );
}
