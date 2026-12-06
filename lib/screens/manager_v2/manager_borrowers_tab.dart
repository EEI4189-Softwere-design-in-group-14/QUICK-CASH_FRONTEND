import 'package:flutter/material.dart';

import 'manager_api.dart';
import 'manager_kit.dart';
import 'manager_borrower_detail.dart';

class ManagerBorrowersTab extends StatefulWidget {
  final ManagerApi api;
  const ManagerBorrowersTab({super.key, required this.api});
  @override
  State<ManagerBorrowersTab> createState() => _ManagerBorrowersTabState();
}

class _ManagerBorrowersTabState extends State<ManagerBorrowersTab> {
  final search = TextEditingController();
  String filter = 'ALL';
  late Future<List<Map<String, dynamic>>> rows;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void refresh() {
    final params = mQuery({'query': search.text.trim(), 'status': filter});
    setState(() {
      rows = widget.api.list('/manager/borrowers?$params');
    });
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(15),
    children: [
      mTitle(
        'Borrowers',
        subtitle: 'Find people by name, phone, NIC or borrower code',
      ),
      TextField(
        controller: search,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => refresh(),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: 'Search people, not IDs',
          suffixIcon: IconButton(
            onPressed: refresh,
            icon: const Icon(Icons.arrow_forward),
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      const SizedBox(height: 12),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final status in [
              'ALL',
              'ACTIVE',
              'OVERDUE',
              'UNASSIGNED',
              'PENDING',
              'APPROVED',
              'REJECTED',
            ])
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(status),
                  selected: filter == status,
                  onSelected: (_) {
                    filter = status;
                    refresh();
                  },
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      FutureBuilder<List<Map<String, dynamic>>>(
        future: rows,
        builder: (context, snap) {
          if (!snap.hasData && !snap.hasError) return mWait();
          if (snap.hasError) return mFailure(snap.error!, refresh);
          final data = snap.data!;
          if (data.isEmpty) return mEmpty('No borrowers match this search.');
          return Column(
            children: data.map((b) {
              return mCard(
                child: InkWell(
                  onTap: () async {
                    await mOpen(
                      context,
                      ManagerBorrowerDetail(
                        api: widget.api,
                        borrowerId: b['borrowerId'],
                      ),
                    );
                    if (mounted) refresh();
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              mText(b, 'fullName'),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          mStatus(mText(b, 'status')),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Code: ${mText(b, 'borrowerCode')}  •  NIC: ${mMask('${b['nic'] ?? ''}')}',
                      ),
                      Text(
                        'Phone: ${mMask('${b['phone'] ?? ''}')}  •  Collector: ${mText(b, 'assignedCollectorName', 'Unassigned')}',
                      ),
                      const SizedBox(height: 7),
                      mPair('Outstanding', mMoney(b['outstandingBalance'])),
                      mPair(
                        'Next unpaid',
                        '${mMoney(b['nextDueAmount'])} · ${mDate(b['nextDueDate'])}',
                      ),
                      mPair(
                        'Missed installments',
                        b['overdueInstallmentCount'],
                      ),
                      const Align(
                        alignment: Alignment.centerRight,
                        child: Icon(Icons.chevron_right, color: managerGreen),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    ],
  );
}
