import 'package:flutter/material.dart';import 'api.dart';import 'theme.dart';
class Detail extends StatefulWidget{final int id;const Detail({super.key,required this.id});@override State<Detail> createState()=>_S();}
class _S extends State<Detail>{Map? d;Future load()async{final r=await Api.get('/invoices/${widget.id}');setState(()=>d=r);}
 @override void initState(){super.initState();load();}
 String problem(List e){for(final x in e){final s='$x';
   if(s.startsWith('DUPLICATE'))return 'Possible duplicate of an invoice already in your books. Check before paying again.';
   if(s.startsWith('PRICE_VARIANCE'))return 'Price mismatch with PO: ${s.split(':').last} billed above PO rate.';
   if(s.contains('NO_PO')||s.contains('PO_NOT_FOUND'))return 'No purchase order found for this invoice.';
   if(s.contains('GSTIN'))return 'Vendor GSTIN does not match the PO.';
   if(s.contains('HIGH_VALUE'))return 'High value invoice. Needs owner approval.';}
  return e.join(', ');}
 @override Widget build(c){if(d==null)return const Scaffold(body:Center(child:CircularProgressIndicator()));
  final ex=(d!['exceptions'] as List? ??[]);final canAct=Api.role!='uploader'&&d!['status']!='posted'&&d!['status']!='rejected';
  return Scaffold(appBar:AppBar(title:Text(d!['invoice_no']??'Invoice')),
   bottomNavigationBar:canAct?SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:Row(children:[
     Expanded(child:OutlinedButton(onPressed:()async{await Api.post('/invoices/${widget.id}/reject');if(c.mounted)Navigator.pop(c);},child:const Text('Reject'))),
     const SizedBox(width:12),Expanded(child:FilledButton(onPressed:()async{await Api.post('/invoices/${widget.id}/approve');if(c.mounted)Navigator.pop(c);},
       child:Text(ex.isEmpty?'Post entry':'Approve & Post')))]))):null,
   body:ListView(padding:const EdgeInsets.all(16),children:[
    Text(d!['vendor']??'',style:Theme.of(c).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.w800)),
    Text(inr(d!['total']),style:Theme.of(c).textTheme.headlineMedium),
    Text('GSTIN ${d!['gstin']??'-'} • PO ${d!['po_number']??'-'} • ${d!['status']}'),
    if(ex.isNotEmpty)Container(margin:const EdgeInsets.symmetric(vertical:16),padding:const EdgeInsets.all(12),
      decoration:BoxDecoration(color:Munim.brick.withOpacity(.08),borderRadius:BorderRadius.circular(8)),
      child:Text(problem(ex),style:const TextStyle(color:Munim.brick))),
    const SizedBox(height:8),const Text('Items',style:TextStyle(fontWeight:FontWeight.w700)),
    for(final i in (d!['line_items'] as List? ??[]))ListTile(contentPadding:EdgeInsets.zero,title:Text('${i['description']}'),
      subtitle:Text('${i['qty']} x ${inr(i['rate'])}'),trailing:Text(inr((i['qty']??0)*(i['rate']??0)))),
    ExpansionTile(title:const Text('Accounting entry'),children:[
      for(final l in (d!['journal'] as List? ??[]))ListTile(title:Text(l['account']),trailing:Text('Dr ${l['debit']}  Cr ${l['credit']}'))]),
    if(Api.role=='uploader')const Text('You can view this invoice. Approval is with the approver.'),
   ]));}
}
