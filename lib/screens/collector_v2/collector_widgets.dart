import 'package:flutter/material.dart';

class CollectorStyle {
  static const green = Color(0xFF087355);
  static const deep = Color(0xFF07523D);
  static const ink = Color(0xFF1C3735);
  static const muted = Color(0xFF516862);
  static const bg = Color(0xFFF5F8F6);
  static const pale = Color(0xFFE8F5EF);

  static String value(Object? v, [String fallback = '-']) {
    final s = '${v ?? ''}'.trim();
    return s.isEmpty ? fallback : s;
  }

  static String money(Object? v) {
    final amount = num.tryParse('${v ?? ''}');
    if (amount == null) return 'LKR -';
    final parts = amount.toStringAsFixed(2).split('.');
    final integer = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return 'LKR $integer.${parts[1]}';
  }

  static int? id(Object? v) =>
      v is num ? v.toInt() : int.tryParse('${v ?? ''}');

  static Widget card({required Widget child}) => Card(
    elevation: 0,
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Color(0xFFDDE8E2)),
    ),
    child: Padding(padding: const EdgeInsets.all(15), child: child),
  );

  static Widget heading(String title, String subtitle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: 22,
          color: ink,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(height: 4),
      Text(subtitle, style: const TextStyle(color: muted, fontSize: 14)),
    ],
  );

  static Widget row(String label, Object? value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: muted)),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            CollectorStyle.value(value),
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w700, color: ink),
          ),
        ),
      ],
    ),
  );

  static Widget error(Object? error, VoidCallback retry) => card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Could not load data',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 7),
        Text('$error', style: const TextStyle(color: muted)),
        const SizedBox(height: 6),
        TextButton.icon(
          onPressed: retry,
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      ],
    ),
  );

  static Widget empty(String message) => card(
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Text(message, style: const TextStyle(color: muted)),
    ),
  );

  static Widget action(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) => card(
    child: InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: pale,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: green),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(color: muted, fontSize: 13),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: muted),
        ],
      ),
    ),
  );

  static void message(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}

class CollectorFuture<T> extends StatelessWidget {
  final Future<T> future;
  final Widget Function(T) builder;
  final VoidCallback retry;
  const CollectorFuture({
    super.key,
    required this.future,
    required this.builder,
    required this.retry,
  });
  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(25),
            child: CircularProgressIndicator(),
          ),
        );
      }
      if (snapshot.hasError) {
        return CollectorStyle.error(snapshot.error, retry);
      }
      if (!snapshot.hasData) {
        return CollectorStyle.empty('No data available.');
      }
      return builder(snapshot.data as T);
    },
  );
}
