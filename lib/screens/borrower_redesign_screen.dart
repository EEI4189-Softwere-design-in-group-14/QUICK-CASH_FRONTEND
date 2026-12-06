import 'package:flutter/material.dart';
import '../core/api_client.dart';
import 'borrower_v2/borrower_shell.dart';

/// Stable login entrypoint; routes BORROWER accounts into V2 modular screens.
/// Existing LoginScreen uses BorrowerRedesignScreen(session: ...).
class BorrowerRedesignScreen extends StatelessWidget {
  final UserSession session;
  const BorrowerRedesignScreen({super.key, required this.session});

  @override
  Widget build(BuildContext context) => BorrowerV2Shell(session: session);
}
