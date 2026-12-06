import 'package:flutter/material.dart';

import '../core/api_client.dart';
import 'collector_v2/collector_shell.dart';

/// Stable login entrypoint. Collector logic lives in separate v2 Dart files.
class CollectorRedesignScreen extends StatelessWidget {
  final UserSession session;
  const CollectorRedesignScreen({super.key, required this.session});

  @override
  Widget build(BuildContext context) => CollectorV2Shell(session: session);
}
