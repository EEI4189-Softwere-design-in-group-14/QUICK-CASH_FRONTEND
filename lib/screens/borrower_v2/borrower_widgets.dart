import 'package:flutter/material.dart';

const qcGreen = Color(0xFF087355);
const qcDeepGreen = Color(0xFF07523D);
const qcBg = Color(0xFFF6F9F7);
const qcInk = Color(0xFF183235);

String borrowerMoney(Object? input) {
  if (input == null) return 'LKR -';
  final amount = num.tryParse('$input');
  if (amount == null) return 'LKR -';
  final pieces = amount.toStringAsFixed(2).split('.');
  final integer = pieces[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (m) => ',',
  );
  return 'LKR $integer.${pieces[1]}';
}

String borrowerDate(Object? input) {
  if (input == null) return '-';
  if (input is DateTime) {
    final y = input.year.toString().padLeft(4, '0');
    final m = input.month.toString().padLeft(2, '0');
    final d = input.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
  return '$input'.split('T').first.split(' ').first;
}

String borrowerLabel(Object? input, [String fallback = '-']) {
  if (input == null || '$input'.trim().isEmpty) return fallback;
  return '$input'.replaceAll('_', ' ');
}

class BorrowerPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const BorrowerPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });
  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Color(0xFFE2EAE6)),
    ),
    child: Padding(padding: padding, child: child),
  );
}

class BorrowerSection extends StatelessWidget {
  final String title;
  final String? subtitle;
  const BorrowerSection(this.title, {super.key, this.subtitle});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w800,
            color: qcInk,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 5),
          Text(
            subtitle!,
            style: const TextStyle(fontSize: 14, color: Color(0xFF506660)),
          ),
        ],
      ],
    ),
  );
}

class BorrowerDataRow extends StatelessWidget {
  final String label;
  final String value;
  const BorrowerDataRow(this.label, this.value, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFF506660), fontSize: 14),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: qcInk,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      ],
    ),
  );
}

class BorrowerTag extends StatelessWidget {
  final String text;
  const BorrowerTag(this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    final upper = text.toUpperCase();
    final color = upper.contains('OVERDUE') || upper.contains('REJECTED')
        ? const Color(0xFFAB3131)
        : upper.contains('PENDING') ||
              upper.contains('DUE') ||
              upper.contains('PARTIAL') ||
              upper.contains('APPROVED')
        ? const Color(0xFF946000)
        : qcGreen;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        borrowerLabel(text),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class BorrowerAsync<T> extends StatelessWidget {
  final Future<T> future;
  final Widget Function(T data) builder;
  const BorrowerAsync({super.key, required this.future, required this.builder});
  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(28),
            child: CircularProgressIndicator(),
          ),
        );
      }
      if (snapshot.hasError) {
        return BorrowerPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Could not load data',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 7),
              Text(
                '${snapshot.error}',
                style: const TextStyle(color: Colors.redAccent),
              ),
            ],
          ),
        );
      }
      if (!snapshot.hasData) return const Text('No data available.');
      return builder(snapshot.data as T);
    },
  );
}

void borrowerOpen(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

void borrowerMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

class BorrowerFeaturePending extends StatelessWidget {
  final String heading;
  final String why;
  const BorrowerFeaturePending({
    super.key,
    required this.heading,
    required this.why,
  });
  @override
  Widget build(BuildContext context) => BorrowerPanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.lock_clock_outlined, color: qcGreen, size: 26),
        const SizedBox(height: 9),
        Text(heading, style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(why, style: const TextStyle(color: Color(0xFF506660))),
      ],
    ),
  );
}
