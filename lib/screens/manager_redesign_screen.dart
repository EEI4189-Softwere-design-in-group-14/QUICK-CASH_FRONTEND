import 'package:flutter/material.dart';

import '../core/api_client.dart';
import 'manager_v2/manager_shell.dart';

/// Stable public entrypoint used by HomeScreen and role-based login routing.
/// The older oversized Manager screen is saved by the installer before swap.
class ManagerRedesignScreen extends StatelessWidget {
  final UserSession session;
  const ManagerRedesignScreen({super.key, required this.session});

  @override
  Widget build(BuildContext context) => ManagerShell(session: session);
}
