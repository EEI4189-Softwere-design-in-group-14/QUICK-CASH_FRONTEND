import 'package:flutter/material.dart';
import 'borrower_api.dart';
import 'borrower_support_page.dart';
import 'borrower_widgets.dart';

class BorrowerComplaintCasesPage extends StatefulWidget {
  final BorrowerApi api;
  const BorrowerComplaintCasesPage({super.key,required this.api});
  @override State<BorrowerComplaintCasesPage> createState()=>_BorrowerComplaintCasesPageState();
}
class _BorrowerComplaintCasesPageState extends State<BorrowerComplaintCasesPage> {
  late Future<List<Map<String,dynamic>>> future;
  @override void initState(){super.initState();_reload();}
  void _reload(){future=widget.api.complaints();}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('My complaint cases'),actions:[IconButton(
      onPressed:()=>setState(_reload),icon:const Icon(Icons.refresh))]),
    body:ListView(padding:const EdgeInsets.all(16),children:[
      const BorrowerSection('My complaints',subtitle:'Cases retrieved from your authenticated backend account'),
      BorrowerAsync<List<Map<String,dynamic>>>(future:future,builder:(cases)=>Column(children:[
        if(cases.isEmpty)const BorrowerPanel(child:Text('No complaints recorded for this account.')),
        for(final c in cases)BorrowerPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('#${c['complaintId']} · ${borrowerLabel(c['subject'])}',
            style:const TextStyle(fontSize:16,fontWeight:FontWeight.w800)),
          const SizedBox(height:7),
          BorrowerDataRow('Category',borrowerLabel(c['category'])),
          BorrowerDataRow('Status',borrowerLabel(c['status'])),
          BorrowerDataRow('Opened',borrowerDate(c['createdAt'])),
          const Divider(),
          Text(borrowerLabel(c['description'])),
          if(c['ownerResponse']!=null)...[
            const SizedBox(height:10),const Text('Owner response',style:TextStyle(fontWeight:FontWeight.bold)),
            Text('${c['ownerResponse']}'),
          ],
          if(c['evidence'] is List && (c['evidence'] as List).isNotEmpty) ...[
            const Divider(),
            Text('${(c['evidence'] as List).length} evidence file(s) attached on backend.'),
          ],
        ])),
        const SizedBox(height:10),
        FilledButton.icon(onPressed:()async{
          await Navigator.of(context).push(MaterialPageRoute<void>(
            builder:(_)=>BorrowerSupportPage(api:widget.api)));
          if(mounted)setState(_reload);
        },icon:const Icon(Icons.add_comment_outlined),label:const Text('New complaint')),
      ])),
    ]),
  );
}
