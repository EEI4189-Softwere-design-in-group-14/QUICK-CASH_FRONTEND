import 'package:flutter/material.dart';
import '../login_screen.dart';
import 'borrower_api.dart';
import 'borrower_widgets.dart';

class BorrowerSecurityPage extends StatefulWidget {
  final BorrowerApi api;
  const BorrowerSecurityPage({super.key, required this.api});
  @override State<BorrowerSecurityPage> createState()=>_BorrowerSecurityPageState();
}
class _BorrowerSecurityPageState extends State<BorrowerSecurityPage> {
  final current=TextEditingController();
  final next=TextEditingController();
  final confirm=TextEditingController();
  bool visible=false;
  bool busy=false;
  @override void dispose(){current.dispose();next.dispose();confirm.dispose();super.dispose();}
  Widget field(String label,TextEditingController c)=>Padding(
    padding:const EdgeInsets.only(bottom:12),child:TextField(controller:c,obscureText:!visible,
      enableSuggestions:false,autocorrect:false,
      decoration:InputDecoration(labelText:label,border:const OutlineInputBorder(),prefixIcon:const Icon(Icons.lock_outline))));
  Future<void> _change() async {
    if(busy || current.text.isEmpty || next.text.length<12 ||
        next.text!=confirm.text || next.text.codeUnits.length>72){
      borrowerMessage(context,'Enter current password and matching new password (12+ characters, max 72 bytes).');return;
    }
    setState(()=>busy=true);
    try {
      await widget.api.changePassword(current.text,next.text);
      current.clear();next.clear();confirm.clear();
      if(!mounted)return;
      await showDialog<void>(context:context,builder:(c)=>AlertDialog(
        title:const Text('Password changed'),
        content:const Text('Saved successfully. Existing borrower login sessions are revoked. Please sign in again.'),
        actions:[FilledButton(onPressed:()=>Navigator.pop(c),child:const Text('Continue'))]));
      if(!mounted)return;
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute<void>(builder:(_)=>const LoginScreen()),(route)=>false);
    } catch(e) {if(mounted)borrowerMessage(context,'$e');}
    finally {if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Profile security')),
    body:SafeArea(child:ListView(padding:const EdgeInsets.all(16),children:[
      const BorrowerSection('Change your password',subtitle:'Authenticated borrower-only password update'),
      BorrowerPanel(child:Column(children:[BorrowerDataRow('Name',widget.api.session.name),
        BorrowerDataRow('Email',widget.api.session.email)])),
      const SizedBox(height:10),
      field('Current password',current),field('New password',next),field('Confirm new password',confirm),
      SwitchListTile.adaptive(title:const Text('Show passwords while editing'),value:visible,
        onChanged:(v)=>setState(()=>visible=v)),
      const SizedBox(height:8),
      FilledButton.icon(onPressed:busy?null:_change,icon:const Icon(Icons.lock_reset),
        label:Text(busy?'Saving...':'Change password')),
    ])),
  );
}
