import 'package:flutter/material.dart';

import 'collector_api.dart';
import 'collector_widgets.dart';

class CollectorFollowupsPage extends StatefulWidget {
  final CollectorApi api;
  final int loanId;
  final String borrowerName;
  const CollectorFollowupsPage({
    super.key,
    required this.api,
    required this.loanId,
    required this.borrowerName,
  });
  @override
  State<CollectorFollowupsPage> createState() => _CollectorFollowupsPageState();
}

class _CollectorFollowupsPageState extends State<CollectorFollowupsPage> {
  static const outcomes = [
    'CONTACTED',
    'PROMISED_TO_PAY',
    'NO_ANSWER',
    'NOT_HOME',
    'OTHER',
  ];
  late Future<List<Map<String, dynamic>>> future;
  final note = TextEditingController();
  String outcome = 'CONTACTED';
  DateTime? nextDate;
  bool submitting = false;
  @override
  void initState() {
    super.initState();
    future = widget.api.followups(widget.loanId);
  }

  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  void reload() => setState(() => future = widget.api.followups(widget.loanId));
  Future<void> chooseDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: nextDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (d != null && mounted) setState(() => nextDate = d);
  }

  Future<void> save() async {
    final message = note.text.trim();
    if (submitting) return;
    if (message.isEmpty || message.length > 500) {
      CollectorStyle.message(
        context,
        'Enter a follow-up note (1–500 characters).',
      );
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Save follow-up note?'),
        content: Text(
          'Borrower: ${widget.borrowerName}\nOutcome: $outcome\n\n$message',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => submitting = true);
    try {
      final date = nextDate;
      final formatted = date == null
          ? null
          : '${date.year}-'
                '${date.month.toString().padLeft(2, '0')}-'
                '${date.day.toString().padLeft(2, '0')}';
      await widget.api.addFollowup(widget.loanId, outcome, message, formatted);
      if (!mounted) return;
      note.clear();
      setState(() => nextDate = null);
      CollectorStyle.message(context, 'Follow-up saved on server.');
      reload();
    } catch (e) {
      if (mounted) CollectorStyle.message(context, 'Could not save: $e');
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Collector follow-ups')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CollectorStyle.heading('Follow-up history', widget.borrowerName),
        const SizedBox(height: 12),
        CollectorStyle.card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Record a new follow-up',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: outcome,
                decoration: const InputDecoration(
                  labelText: 'Outcome',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final s in outcomes)
                    DropdownMenuItem(
                      value: s,
                      child: Text(s.replaceAll('_', ' ')),
                    ),
                ],
                onChanged: submitting
                    ? null
                    : (v) {
                        if (v != null) setState(() => outcome = v);
                      },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: note,
                maxLines: 3,
                maxLength: 500,
                enabled: !submitting,
                decoration: const InputDecoration(
                  labelText: 'Note',
                  border: OutlineInputBorder(),
                ),
              ),
              OutlinedButton.icon(
                onPressed: submitting ? null : chooseDate,
                icon: const Icon(Icons.event),
                label: Text(
                  nextDate == null
                      ? 'Optional next follow-up date'
                      : 'Next: ${nextDate!.year}-${nextDate!.month}-${nextDate!.day}',
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: submitting ? null : save,
                icon: const Icon(Icons.save_outlined),
                label: Text(submitting ? 'Saving...' : 'Review & save note'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        CollectorFuture<List<Map<String, dynamic>>>(
          future: future,
          retry: reload,
          builder: (rows) => rows.isEmpty
              ? CollectorStyle.empty('No follow-ups recorded yet.')
              : Column(
                  children: [
                    for (final row in rows)
                      CollectorStyle.card(
                        child: Column(
                          children: [
                            CollectorStyle.row('Outcome', row['outcome']),
                            CollectorStyle.row('Note', row['note']),
                            CollectorStyle.row('Recorded', row['createdAt']),
                            CollectorStyle.row(
                              'Next follow-up',
                              row['nextFollowUpDate'],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ],
    ),
  );
}
