import 'package:flutter/material.dart';

const managerGreen = Color(0xFF08634C);
const managerMint = Color(0xFFE0F2EB);
const managerCanvas = Color(0xFFF7FAF8);

String mText(Map<String, dynamic> row, String key, [String missing = '—']) {
  final value = row[key];
  if (value == null || '$value'.trim().isEmpty) return missing;
  return '$value';
}

String mMoney(Object? value) {
  final number = num.tryParse('${value ?? ''}');
  if (number == null) return 'LKR —';
  final pieces = number.toStringAsFixed(2).split('.');
  final grouped = pieces[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ',',
  );
  return 'LKR $grouped.${pieces[1]}';
}

String mDate(Object? value) {
  final raw = '${value ?? ''}';
  if (raw.isEmpty || raw == 'null') return '—';
  return raw.length >= 10 ? raw.substring(0, 10) : raw;
}

String mMask(String? input, {int keep = 4}) {
  final text = (input ?? '').trim();
  if (text.isEmpty) return '—';
  if (text.length <= keep) return text;
  return '••••${text.substring(text.length - keep)}';
}

Widget mTitle(String title, {String? subtitle}) => Padding(
  padding: const EdgeInsets.only(bottom: 12),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
      ),
      if (subtitle != null) ...[
        const SizedBox(height: 5),
        Text(subtitle, style: TextStyle(color: Colors.grey.shade700)),
      ],
    ],
  ),
);

Widget mCard({required Widget child}) => Card(
  elevation: 0,
  color: Colors.white,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
    side: BorderSide(color: Colors.grey.shade200),
  ),
  child: Padding(padding: const EdgeInsets.all(14), child: child),
);

Widget mPair(String label, Object? value) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 5),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Text(label, style: TextStyle(color: Colors.grey.shade700)),
      ),
      Expanded(
        child: Text(
          '${value ?? '—'}',
          textAlign: TextAlign.right,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    ],
  ),
);

Widget mStatus(String value) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
  decoration: BoxDecoration(
    color: managerMint,
    borderRadius: BorderRadius.circular(9),
  ),
  child: Text(
    value.replaceAll('_', ' '),
    style: const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      color: managerGreen,
    ),
  ),
);

Widget mWait() => const Center(
  child: Padding(
    padding: EdgeInsets.all(28),
    child: CircularProgressIndicator(),
  ),
);

Widget mEmpty(String text) => mCard(
  child: Padding(
    padding: const EdgeInsets.symmetric(vertical: 20),
    child: Center(child: Text(text, textAlign: TextAlign.center)),
  ),
);

Widget mFailure(Object error, VoidCallback retry) => mCard(
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Could not load data',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 7),
      Text('$error'),
      TextButton.icon(
        onPressed: retry,
        icon: const Icon(Icons.refresh),
        label: const Text('Retry'),
      ),
    ],
  ),
);

Future<void> mOpen(BuildContext context, Widget page) async {
  await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
}

void mToast(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

Future<bool> mConfirm(
  BuildContext context,
  String title,
  String description,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(title),
      content: Text(description),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialog, true),
          child: const Text('Confirm'),
        ),
      ],
    ),
  );
  return result == true;
}

String mQuery(Map<String, String> data) => data.entries
    .map(
      (e) =>
          '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}',
    )
    .join('&');
