import 'package:flutter/material.dart';

import 'collector_api.dart';
import 'collector_borrower_profile_page.dart';
import 'collector_widgets.dart';

class CollectorSearchTab extends StatefulWidget {
  final CollectorApi api;
  const CollectorSearchTab({super.key, required this.api});
  @override
  State<CollectorSearchTab> createState() => _CollectorSearchTabState();
}

class _CollectorSearchTabState extends State<CollectorSearchTab> {
  final controller = TextEditingController();
  Future<List<Map<String, dynamic>>>? searchFuture;
  String? error;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void search() {
    final query = controller.text.trim();
    if (query.length < 2) {
      setState(() {
        error = 'Enter at least 2 characters.';
        searchFuture = null;
      });
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      error = null;
      searchFuture = widget.api.search(query);
    });
  }

  Future<void> open(Map<String, dynamic> item) async {
    if (CollectorStyle.id(item['loanId']) == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            CollectorBorrowerProfilePage(api: widget.api, borrower: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CollectorStyle.heading(
        'Find borrower',
        'Search authorized assignments by name, phone or borrower code',
      ),
      const SizedBox(height: 14),
      TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => search(),
        decoration: InputDecoration(
          labelText: 'Name / phone / code',
          border: const OutlineInputBorder(),
          prefixIcon: const Icon(Icons.person_search_outlined),
          suffixIcon: IconButton(
            tooltip: 'Search',
            onPressed: search,
            icon: const Icon(Icons.search),
          ),
        ),
      ),
      const SizedBox(height: 10),
      FilledButton.icon(
        onPressed: search,
        icon: const Icon(Icons.search),
        label: const Text('Find assigned borrower'),
      ),
      if (error != null)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(error!, style: const TextStyle(color: Colors.red)),
        ),
      const SizedBox(height: 13),
      if (searchFuture == null)
        CollectorStyle.empty(
          'Results appear after you search. No other collectors\' customers are shown.',
        )
      else
        CollectorFuture<List<Map<String, dynamic>>>(
          future: searchFuture!,
          retry: search,
          builder: (rows) => rows.isEmpty
              ? CollectorStyle.empty(
                  'No authorized borrowers match this search.',
                )
              : Column(
                  children: [
                    for (final row in rows)
                      CollectorStyle.action(
                        CollectorStyle.value(row['borrowerName']),
                        '${CollectorStyle.value(row['phone'])} · '
                        '${CollectorStyle.value(row['borrowerCode'])}\n'
                        'Loan ${CollectorStyle.value(row['loanCode'])} · '
                        'Outstanding ${CollectorStyle.money(row['outstandingBalance'])}',
                        Icons.account_circle_outlined,
                        () => open(row),
                      ),
                  ],
                ),
        ),
    ],
  );
}
