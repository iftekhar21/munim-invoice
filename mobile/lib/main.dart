import 'dart:convert'; import 'package:flutter/material.dart'; import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
const api=String.fromEnvironment('API_BASE', defaultValue:'http://10.0.2.2:8000');
void main()=>runApp(const App());
class App extends StatelessWidget{const App({super.key});@override Widget build(c)=>MaterialApp(theme:ThemeData(useMaterial3:true,colorSchemeSeed:Colors.teal),home:const Home());}
class Home extends StatefulWidget{const Home({super.key});@override State<Home> createState()=>_Home();}
class _Home extends State<Home>{
 List items=[]; String filter='all';
 Future load() async { final r=await http.get(Uri.parse('$api/invoices${filter=="all"?"":"?status=$filter"}')); setState(()=>items=jsonDecode(r.body)); }
 @override void initState(){super.initState();load();}
 Future upload() async { final p=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['pdf','jpg','jpeg','png'],withData:true);
   if(p==null)return; final req=http.MultipartRequest('POST',Uri.parse('$api/invoices/upload'))..files.add(http.MultipartFile.fromBytes('file',p.files.single.bytes!,filename:p.files.single.name));
   await req.send(); load(); }
 @override Widget build(c)=>Scaffold(appBar:AppBar(title:const Text('Invoices')),
  floatingActionButton:FloatingActionButton.extended(onPressed:upload,icon:const Icon(Icons.upload_file),label:const Text('Upload')),
  body:RefreshIndicator(onRefresh:load,child:ListView(children:[
   Wrap(spacing:8,children:[for(final f in ['all','exception','approved','posted','duplicate']) ChoiceChip(label:Text(f),selected:filter==f,onSelected:(_){filter=f;load();})]),
   for(final i in items) ListTile(leading:Icon(i['channel']=='whatsapp'?Icons.chat:i['channel']=='email'?Icons.email:Icons.upload_file),
     title:Text('${i['vendor']??'Processing…'}  ${i['invoice_no']??''}'), subtitle:Text('${i['channel']} • ${i['status']} • ${(i['exceptions'] as List).join(', ')}'),
     trailing:Text('₹${i['total']??'-'}'), onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>Detail(id:i['id']))).then((_)=>load())),
  ])));
}
class Detail extends StatelessWidget{final int id;const Detail({super.key,required this.id});
 @override Widget build(c)=>Scaffold(appBar:AppBar(title:Text('Invoice #$id')),body:FutureBuilder(
  future:http.get(Uri.parse('$api/invoices/$id')),builder:(c,s){ if(!s.hasData)return const Center(child:CircularProgressIndicator());
   final d=jsonDecode(s.data!.body); return ListView(padding:const EdgeInsets.all(16),children:[
    Text('${d['vendor']}',style:Theme.of(c).textTheme.headlineSmall), Text('GSTIN ${d['gstin']} • PO ${d['po_number']} • ₹${d['total']}'),
    const SizedBox(height:16), const Text('Exceptions',style:TextStyle(fontWeight:FontWeight.bold)),
    for(final e in d['exceptions']) Chip(label:Text(e)),
    const SizedBox(height:16), const Text('Accounting entry',style:TextStyle(fontWeight:FontWeight.bold)),
    for(final l in d['journal']) ListTile(title:Text(l['account']),trailing:Text('Dr ${l['debit']}  Cr ${l['credit']}')),
    Row(children:[Expanded(child:FilledButton(onPressed:()async{await http.post(Uri.parse('$api/invoices/$id/approve'));Navigator.pop(c);},child:const Text('Approve & Post'))),
     const SizedBox(width:12), Expanded(child:OutlinedButton(onPressed:()async{await http.post(Uri.parse('$api/invoices/$id/reject'));Navigator.pop(c);},child:const Text('Reject')))]),
   ]);}));
}
