import 'package:flutter/material.dart';

/// Visual tokens derived from the 13-page QuickCash Manager App Redesign PDF.
class QcDesign {
  static const green = Color(0xFF086445);
  static const darkGreen = Color(0xFF064C37);
  static const ink = Color(0xFF173448);
  static const mint = Color(0xFFE4F4EC);
  static const canvas = Color(0xFFF7F9F7);
  static const line = Color(0xFFE2E9E5);
  static const grey = Color(0xFF42554D);

  static const gap = SizedBox(height: 12);

  static Widget card({required Widget child, EdgeInsets? padding}) => Container(
        padding: padding ?? const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: line),
        ),
        child: child,
      );

  static Widget heading(String title, {String? subtitle}) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: ink)),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: grey)),
          ],
        ],
      );

  static Widget badge(String label, {Color? color}) {
    final c = color ?? green;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.11), borderRadius: BorderRadius.circular(30)),
      child: Text(label.replaceAll('_', ' '),
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c)),
    );
  }

  static Widget labeledValue(String label, Object? value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(label, style: const TextStyle(color: grey, fontSize: 14, fontWeight: FontWeight.w600))),
          Expanded(
              child: Text('${value ?? '-'}', textAlign: TextAlign.end,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: ink))),
        ]),
      );
}
