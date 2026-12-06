import 'package:flutter/material.dart';

import 'admin_api.dart';
import 'admin_widgets.dart';

class AdminCreateManagerPage extends StatefulWidget {
  final AdminApi api;
  const AdminCreateManagerPage({super.key, required this.api});
  @override
  State<AdminCreateManagerPage> createState() => _AdminCreateManagerPageState();
}

class _AdminCreateManagerPageState extends State<AdminCreateManagerPage> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _saving = false;
  bool _hidePassword = true;

  @override
  void dispose() {
    for (final controller in [_name, _email, _phone, _password, _confirm]) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget _input(
    String label,
    TextEditingController controller, {
    required String? Function(String?) validator,
    TextInputType? keyboard,
    bool secret = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: controller,
      enabled: !_saving,
      obscureText: secret && _hidePassword,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: secret
            ? IconButton(
                icon: Icon(
                  _hidePassword ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () => setState(() => _hidePassword = !_hidePassword),
              )
            : null,
      ),
      validator: validator,
    ),
  );

  Future<void> _submit() async {
    if (!_key.currentState!.validate()) {
      return;
    }
    final okay = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Manager account?'),
        content: Text(
          'This will create an ACTIVE Manager account for ${_name.text.trim()}. '
          'Only trusted staff should receive Manager permissions.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Create account'),
          ),
        ],
      ),
    );
    if (okay != true || !mounted) return;
    setState(() => _saving = true);
    try {
      await widget.api.createManager(
        name: _name.text,
        email: _email.text,
        phone: _phone.text,
        password: _password.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$error')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Create Manager')),
    backgroundColor: qcBackground,
    body: Form(
      key: _key,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          qcPageTitle(
            'New manager account',
            'Only OWNER can grant Manager permissions.',
          ),
          _input(
            'Full name *',
            _name,
            validator: (v) =>
                (v ?? '').trim().isEmpty ? 'Enter full name' : null,
          ),
          _input(
            'Email *',
            _email,
            keyboard: TextInputType.emailAddress,
            validator: (v) =>
                RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((v ?? '').trim())
                ? null
                : 'Enter a valid email',
          ),
          _input(
            'Phone *',
            _phone,
            keyboard: TextInputType.phone,
            validator: (v) =>
                RegExp(r'^(?:\+94|0)\d{9}$').hasMatch((v ?? '').trim())
                ? null
                : 'Enter a valid Sri Lankan number',
          ),
          _input(
            'Initial password *',
            _password,
            secret: true,
            validator: (v) => (v ?? '').length < 12 || (v ?? '').length > 72
                ? 'Use 12–72 characters'
                : null,
          ),
          _input(
            'Confirm password *',
            _confirm,
            secret: true,
            validator: (v) =>
                v == _password.text ? null : 'Passwords do not match',
          ),
          qcUnavailable(
            'Role: MANAGER (fixed)',
            'Creating an account will grant MANAGER permissions only. '
                'Admin role cannot be assigned by this form.',
            Icons.shield_outlined,
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _saving ? null : _submit,
            icon: const Icon(Icons.person_add_alt_1),
            label: Text(_saving ? 'Creating…' : 'Create Manager Account'),
          ),
        ],
      ),
    ),
  );
}
