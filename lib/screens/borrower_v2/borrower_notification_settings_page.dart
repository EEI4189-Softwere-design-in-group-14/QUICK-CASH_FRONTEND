import 'package:flutter/material.dart';
import 'borrower_api.dart';
import 'borrower_widgets.dart';

class BorrowerNotificationSettingsPage extends StatefulWidget {
  final BorrowerApi api;
  const BorrowerNotificationSettingsPage({super.key,required this.api});
  @override State<BorrowerNotificationSettingsPage> createState()=>_BorrowerNotificationSettingsPageState();
}
class _BorrowerNotificationSettingsPageState extends State<BorrowerNotificationSettingsPage> {
  bool loanUpdates=true,paymentReminders=true,receipts=true,smsAlerts=false;
  bool loading=true,busy=false;
  String? error;
  @override void initState(){super.initState();_load();}
  Future<void> _load() async {
    try {final data=await widget.api.notificationSettings();
      if(!mounted)return;
      setState(() {loanUpdates=data['loanUpdates']==true;
        paymentReminders=data['paymentReminders']==true;
        receipts=data['paymentNotifications']==true;
        smsAlerts=data['smsAlerts']==true;loading=false;});
    }catch(e){if(mounted)setState((){error='$e';loading=false;});}
  }
  Future<void> _save() async {
    if(busy||loading)return;
    setState(()=>busy=true);
    try {await widget.api.saveNotificationSettings({
      'loanUpdates':loanUpdates,'paymentReminders':paymentReminders,
      'paymentNotifications':receipts,'smsAlerts':smsAlerts,
    });
    if(mounted)borrowerMessage(context,'Preferences saved on backend.');
    }catch(e){if(mounted)borrowerMessage(context,'$e');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Notification settings')),
    body:ListView(padding:const EdgeInsets.all(16),children:[
      const BorrowerSection('Alert preferences',subtitle:'Saved securely to your borrower account'),
      if(loading)const Center(child:CircularProgressIndicator()),
      if(error!=null)BorrowerPanel(child:Text(error!,style:const TextStyle(color:Colors.red))),
      if(!loading&&error==null)...[
        BorrowerPanel(child:Column(children:[
          SwitchListTile.adaptive(value:loanUpdates,title:const Text('Loan application decisions'),
            onChanged:busy?null:(v)=>setState(()=>loanUpdates=v)),
          const Divider(),
          SwitchListTile.adaptive(value:paymentReminders,title:const Text('Repayment reminders'),
            onChanged:busy?null:(v)=>setState(()=>paymentReminders=v)),
          const Divider(),
          SwitchListTile.adaptive(value:receipts,title:const Text('Payment notifications'),
            onChanged:busy?null:(v)=>setState(()=>receipts=v)),
          const Divider(),
          SwitchListTile.adaptive(value:smsAlerts,title:const Text('SMS alerts'),
            onChanged:busy?null:(v)=>setState(()=>smsAlerts=v)),
        ])),
        const BorrowerPanel(child:Text('These settings are stored on the server. SMS delivery and reminder dispatch are governed by separate backend services and may not yet honor every preference.')),
        const SizedBox(height:12),
        FilledButton.icon(onPressed:busy?null:_save,icon:const Icon(Icons.save_outlined),
          label:Text(busy?'Saving...':'Save alert preferences')),
      ],
    ]),
  );
}
