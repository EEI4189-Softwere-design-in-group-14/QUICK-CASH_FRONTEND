import 'package:flutter/material.dart';
import 'borrower_api.dart';
import 'borrower_complaint_cases_page.dart';
import 'borrower_widgets.dart';

class BorrowerSupportPage extends StatefulWidget {
  final BorrowerApi api;
  const BorrowerSupportPage({super.key,required this.api});
  @override State<BorrowerSupportPage> createState()=>_BorrowerSupportPageState();
}
class _BorrowerSupportPageState extends State<BorrowerSupportPage> {
  final subject=TextEditingController();
  final description=TextEditingController();
  final reference=TextEditingController();
  String category='Incorrect payment';
  bool consent=false,busy=false;
  @override void dispose(){subject.dispose();description.dispose();reference.dispose();super.dispose();}
  Future<void> _submit() async {
    if(busy||!consent||subject.text.trim().length<5||description.text.trim().length<10){
      borrowerMessage(context,'Confirm the details and enter a subject (5+) and description (10+ characters).');return;
    }
    final ref = reference.text.trim();
    final details = ref.isEmpty ? description.text.trim()
        : '${description.text.trim()}\nReference provided by borrower: $ref';
    if(details.length>5000){borrowerMessage(context,'Description is too long.');return;}
    final confirmed=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(
      title:const Text('Submit complaint?'),
      content:const Text('This will create a real complaint case in the backend.'),
      actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Back')),
        FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Submit'))]));
    if(confirmed!=true||!mounted)return;
    setState(()=>busy=true);
    try {
      final caseData=await widget.api.submitComplaint({
        'category':category,'subject':subject.text.trim(),'description':details,
      });
      if(!mounted)return;
      borrowerMessage(context,'Complaint #${caseData['complaintId']} saved on backend.');
      Navigator.pop(context);
    }catch(e){if(mounted)borrowerMessage(context,'$e');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Complaints & support')),
    body:SafeArea(child:ListView(padding:const EdgeInsets.all(17),children:[
      const BorrowerSection('Report an issue',subtitle:'A real case is created on your borrower account'),
      BorrowerPanel(child:Column(children:[
        const Text('Only share information related to your own loan or payment.'),
        const SizedBox(height:8),
        DropdownButtonFormField<String>(initialValue:category,decoration:const InputDecoration(labelText:'Complaint type',border:OutlineInputBorder()),
          items:const ['Incorrect payment','Staff conduct','Loan information','Privacy concern','Other']
              .map((s)=>DropdownMenuItem(value:s,child:Text(s))).toList(),
          onChanged:busy?null:(v){if(v!=null)setState(()=>category=v);}),
      ])),
      const SizedBox(height:10),
      TextField(controller:subject,maxLength:150,decoration:const InputDecoration(labelText:'Subject (required)',border:OutlineInputBorder())),
      const SizedBox(height:10),
      TextField(controller:reference,maxLength:100,decoration:const InputDecoration(labelText:'My loan/payment reference (optional)',border:OutlineInputBorder())),
      const SizedBox(height:10),
      TextField(controller:description,maxLines:5,maxLength:2000,
        decoration:const InputDecoration(labelText:'Describe what happened',border:OutlineInputBorder())),
      const SizedBox(height:9),
      const BorrowerPanel(child:Text('This form submits text complaints. Evidence (PDF/JPG/PNG) upload needs a separate secure file-picker integration; do not assume attachments were uploaded.')),
      CheckboxListTile(value:consent,onChanged:busy?null:(v)=>setState(()=>consent=v??false),
        title:const Text('I confirm this issue relates to my account and is accurate.')),
      FilledButton.icon(onPressed:busy?null:_submit,icon:const Icon(Icons.send_outlined),
        label:Text(busy?'Submitting...':'Submit complaint')),
      const SizedBox(height:10),
      OutlinedButton.icon(onPressed:()=>borrowerOpen(context,BorrowerComplaintCasesPage(api:widget.api)),
        icon:const Icon(Icons.list_alt_outlined),label:const Text('My complaint cases')),
    ])),
  );
}
