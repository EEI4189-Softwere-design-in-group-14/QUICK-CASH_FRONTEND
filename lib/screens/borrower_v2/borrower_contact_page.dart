import 'package:flutter/material.dart';
import 'borrower_api.dart';
import 'borrower_widgets.dart';

class BorrowerContactPage extends StatefulWidget {
  final BorrowerApi api;
  const BorrowerContactPage({super.key, required this.api});
  @override State<BorrowerContactPage> createState() => _BorrowerContactPageState();
}
class _BorrowerContactPageState extends State<BorrowerContactPage> {
  final phone = TextEditingController();
  final address = TextEditingController();
  final occupation = TextEditingController();
  final password = TextEditingController();
  bool loading = true;
  bool busy = false;
  String? error;
  Map<String,dynamic>? profile;
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    try {
      final data = await widget.api.profile();
      if (!mounted) return;
      setState(() {profile=data;phone.text='${data['phone'] ?? ''}';
        address.text='${data['address'] ?? ''}';occupation.text='${data['occupation'] ?? ''}';loading=false;});
    } catch(e) {if(mounted)setState(() {error='$e';loading=false;});}
  }
  Future<void> _save() async {
    if (busy || loading) return;
    if (!RegExp(r'^(?:\+94|0)\d{9}$').hasMatch(phone.text.trim()) ||
        address.text.trim().length < 5 || address.text.trim().length > 250 ||
        password.text.isEmpty) {
      borrowerMessage(context,'Enter valid phone/address and current password.');return;
    }
    setState(() => busy=true);
    try {
      final result = await widget.api.updateProfile({
        'phone':phone.text.trim(), 'address':address.text.trim(),
        'occupation':occupation.text.trim(), 'currentPassword':password.text,
      });
      password.clear();
      if (!mounted) return;
      setState(() => profile=result);
      borrowerMessage(context,'Contact details saved on backend.');
    } catch(e) {if(mounted)borrowerMessage(context,'$e');}
    finally {if(mounted)setState(() => busy=false);}
  }
  @override void dispose(){phone.dispose();address.dispose();occupation.dispose();password.dispose();super.dispose();}
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Update contact details')),
    body: SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      const BorrowerSection('My contact details', subtitle: 'Secure borrower-owned profile'),
      if (loading) const Center(child: CircularProgressIndicator()),
      if (error!=null) BorrowerPanel(child: Text(error!, style: const TextStyle(color:Colors.red))),
      if (profile!=null) ...[
        BorrowerPanel(child: Column(children: [
          BorrowerDataRow('Name', borrowerLabel(profile!['fullName'])),
          BorrowerDataRow('Email', borrowerLabel(profile!['email'])),
          BorrowerDataRow('NIC', borrowerLabel(profile!['maskedNic'])),
        ])),
        const SizedBox(height: 10),
        TextField(controller:phone,keyboardType:TextInputType.phone,decoration: const InputDecoration(labelText:'Phone number',border:OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller:address,maxLines:3,decoration: const InputDecoration(labelText:'Address',border:OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller:occupation,decoration: const InputDecoration(labelText:'Occupation (optional)',border:OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller:password,obscureText:true,enableSuggestions:false,autocorrect:false,
          decoration: const InputDecoration(labelText:'Current password (required to save)',border:OutlineInputBorder())),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed:busy ? null : _save,
          icon: const Icon(Icons.save_outlined),label:Text(busy?'Saving...':'Save contact changes')),
      ],
    ])),
  );
}
