import 'package:flutter/material.dart';

const qcGreen = Color(0xFF086548);
const qcBackground = Color(0xFFF6F9F7);
const qcMuted = Color(0xFF4A6156);

String qcText(Object? value, {String fallback = 'Not available'}) {
  if (value == null || value.toString().trim().isEmpty) return fallback;
  return value.toString();
}

String qcMoney(Object? value) {
  final amount = num.tryParse(value?.toString() ?? '');
  return amount == null ? 'LKR -' : 'LKR ${amount.toStringAsFixed(2)}';
}

String qcDate(Object? value) {
  final raw = qcText(value, fallback: '-');
  if (raw == '-') return raw;
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return raw;
  return '${parsed.year}-${parsed.month.toString().padLeft(2, '0')}-'
      '${parsed.day.toString().padLeft(2, '0')}';
}

String qcPhoneMasked(Object? phone) {
  final value = qcText(phone, fallback: '-');
  if (value.length < 4) return value;
  return '••••••${value.substring(value.length - 4)}';
}

Widget qcPageTitle(String title, String description) => Padding(
  padding: const EdgeInsets.only(bottom: 16),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 5),
      Text(description, style: const TextStyle(color: qcMuted)),
    ],
  ),
);

Widget qcCard(Widget child) => Card(
  elevation: 0,
  color: Colors.white,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
    side: const BorderSide(color: Color(0xFFE1E8E3)),
  ),
  child: Padding(padding: const EdgeInsets.all(16), child: child),
);

Widget qcStat(String label, String value, IconData icon) => qcCard(
  Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: qcGreen, size: 22),
      const SizedBox(height: 10),
      Text(
        value,
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      const SizedBox(height: 5),
      Text(label, style: const TextStyle(color: qcMuted, fontSize: 12)),
    ],
  ),
);

Widget qcDataRow(String label, Object? value) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 7),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Text(label, style: const TextStyle(color: qcMuted)),
      ),
      Expanded(
        child: Text(
          qcText(value),
          textAlign: TextAlign.end,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    ],
  ),
);

Widget qcStatus(String status) {
  final active = status.toUpperCase() == 'ACTIVE';
  return Container(
    decoration: BoxDecoration(
      color: active ? const Color(0xFFE0F5E9) : const Color(0xFFFCE8E8),
      borderRadius: BorderRadius.circular(30),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    child: Text(
      status.replaceAll('_', ' '),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: active ? qcGreen : const Color(0xFF963E3E),
      ),
    ),
  );
}

Widget qcEmpty(String message, {IconData icon = Icons.info_outline}) => Center(
  child: Padding(
    padding: const EdgeInsets.all(25),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: qcMuted, size: 35),
        const SizedBox(height: 12),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: qcMuted),
        ),
      ],
    ),
  ),
);

Widget qcUnavailable(String title, String explanation, IconData icon) => qcCard(
  Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: qcGreen),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            Text(
              explanation,
              style: const TextStyle(color: qcMuted, fontSize: 12),
            ),
          ],
        ),
      ),
    ],
  ),
);

Widget qcLoad<T>(
  Future<T> future,
  Widget Function(T) build, {
  VoidCallback? retry,
}) => FutureBuilder<T>(
  future: future,
  builder: (context, snapshot) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (snapshot.hasError) {
      return qcCard(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(height: 9),
            Text('${snapshot.error}', textAlign: TextAlign.center),
            if (retry != null)
              TextButton(onPressed: retry, child: const Text('Retry')),
          ],
        ),
      );
    }
    return build(snapshot.data as T);
  },
);
