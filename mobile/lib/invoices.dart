import 'package:flutter/material.dart';import 'package:file_picker/file_picker.dart';import 'api.dart';import 'detail.dart';import 'theme.dart';
class Invoices extends StatefulWidget{const Invoices({super.key});@override State<Invoices> createState()=>_S();}
class _S extends State<Invoices>{List items=[];String filter='action',q='';
 Future load()async{final d=await Api.get('/invoices');setState(()=>items=d is List?d:[]);}
 @override void initState(){super.initState();load();}
 bool show(i){if(q.isNotEmpty&&!'${i['vendor']} ${i['invoice_no']}'.toLowerCase().contains(q.toLowerCase()))return false;
  if(filter=='action')return i['status']=='exception'||i['status']=='approved';
  if(filter=='done')return i['status']=='posted'||i['status']=='rejected';return true;}
 String label(i){final e=(i['exceptions'] as List? ??[]);if(e.any((x)=>'$x'.startsWith('DUPLICATE')))return 'Duplicate';
  if(e.any((x)=>'$x'.startsWith('PRICE')))return 'Price mismatch';if(e.any((x)=>'$x'.contains('PO')))return 'No PO';
  return {'approved':'Ready to post','posted':'Posted','rejected':'Rejected','exception':'Needs action'}[i['status']]??i['status'];}
 Future add()async{showModalBottomSheet(context:context,builder:(c)=>SafeArea(child:Column(mainAxisSize:MainAxisSize.min,children:[
  ListTile(leading:const Icon(Icons.upload_file),title:const Text('Upload PDF / photo'),onTap:()async{Navigator.pop(c);
    final p=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['pdf','jpg','jpeg','png'],withData:true);
    if(p!=null){await Api.upload(p.files.single.name,p.files.single.bytes!);load();}}),
  const ListTile(leading:Icon(Icons.chat),title:Text('WhatsApp'),subtitle:Text('Vendors send invoices to your Munim number')),
  const ListTile(leading:Icon(Icons.email),title:Text('Email'),subtitle:Text('Forward invoices to your Munim email')),
 ])));}
 @override Widget build(c){final action=items.where((i)=>i['status']=='exception'||i['status']=='approved').length;
  final posted=items.where((i)=>i['status']=='posted').toList();
  final amt=posted.fold<double>(0,(s,i)=>s+(double.tryParse('${i['total']}')??0));
  return Scaffold(floatingActionButton:FloatingActionButton.extended(onPressed:add,backgroundColor:Munim.ink,foregroundColor:Munim.paper,icon:const Icon(Icons.add),label:const Text('Add invoice')),
  body:RefreshIndicator(onRefresh:load,child:ListView(padding:const EdgeInsets.all(16),children:[
   Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text('$action needs action'),Text('${posted.length} posted'),Text(inr(amt))]),
   const Divider(height:32),
   TextField(onChanged:(v)=>setState(()=>q=v),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Search vendor or invoice no')),
   const SizedBox(height:12),Wrap(spacing:8,children:[for(final f in [('action','Needs action'),('done','Done'),('all','All')])
     ChoiceChip(label:Text(f.$2),selected:filter==f.$1,onSelected:(_)=>setState(()=>filter=f.$1))]),
   for(final i in items.where(show))ListTile(contentPadding:EdgeInsets.zero,
     title:Text(i['vendor']??'Processing…',style:const TextStyle(fontWeight:FontWeight.w600)),
     subtitle:Text('${i['invoice_no']??''} • ${i['channel']} • ${label(i)}'),
     trailing:Text(inr(i['total']),style:const TextStyle(fontWeight:FontWeight.w700)),
     onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>Detail(id:i['id']))).then((_)=>load())),
   if(items.where(show).isEmpty)const Padding(padding:EdgeInsets.only(top:64),child:Center(child:Text('Nothing here.'))),
  ])));}
}
