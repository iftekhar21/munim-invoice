import 'dart:convert';import 'package:http/http.dart' as http;
const base=String.fromEnvironment('API_BASE',defaultValue:'http://10.0.2.2:8000');
const demo=bool.fromEnvironment('DEMO',defaultValue:false);
class Api{
 static String? token; static String role='owner';
 static Map<String,String> get h=>{'Content-Type':'application/json',if(token!=null)'Authorization':'Bearer $token'};
 static final _inv=[
 {'id':1,'vendor':'Sharma Steel Traders','invoice_no':'INV-2041','channel':'whatsapp','status':'exception','total':'118000','exceptions':['DUPLICATE_EXACT:7']},
 {'id':2,'vendor':'Patel Packaging','invoice_no':'PP-881','channel':'email','status':'exception','total':'63720','exceptions':['PRICE_VARIANCE:Packing Box Large']},
 {'id':3,'vendor':'Kumar Electricals','invoice_no':'KE-119','channel':'upload','status':'approved','total':'47200','exceptions':[]},
 {'id':4,'vendor':'Sharma Steel Traders','invoice_no':'INV-2036','channel':'email','status':'posted','total':'88500','exceptions':[]}];
 static Future<dynamic> get(String p)async{if(demo){if(p=='/invoices')return _inv;
   final i=_inv.firstWhere((e)=>p.endsWith('/${e['id']}'),orElse:()=>_inv.first);
   return {...i,'gstin':'29ABCDE1234F1Z5','po_number':'PO-1001','line_items':[{'description':'Steel Rod 12mm','qty':100,'rate':1000}],
    'journal':[{'account':'Purchases','debit':'100000','credit':'0'},{'account':'Input CGST','debit':'9000','credit':'0'},
    {'account':'Input SGST','debit':'9000','credit':'0'},{'account':'TDS Payable','debit':'0','credit':'2000'},
    {'account':'Vendor Payable','debit':'0','credit':'116000'}]};}final r=await http.get(Uri.parse('$base$p'),headers:h);return jsonDecode(r.body);}
 static Future<dynamic> post(String p,[Object? b])async{if(demo){
   if(p.contains('/otp/verify'))return {'access_token':'demo','role':'owner'};
   if(p.contains('/approve')){final id=int.parse(p.split('/')[2]);_inv.firstWhere((e)=>e['id']==id)['status']='posted';}
   if(p.contains('/reject')){final id=int.parse(p.split('/')[2]);_inv.firstWhere((e)=>e['id']==id)['status']='rejected';}
   return {'ok':true};}final r=await http.post(Uri.parse('$base$p'),headers:h,body:b==null?null:jsonEncode(b));return r.body.isEmpty?{}:jsonDecode(r.body);}
 static Future<void> upload(String name,List<int> bytes)async{final q=http.MultipartRequest('POST',Uri.parse('$base/invoices/upload'))..headers.addAll(h)..files.add(http.MultipartFile.fromBytes('file',bytes,filename:name));await q.send();}
}
String inr(dynamic v){final n=double.tryParse('$v')??0;return '₹${n.toStringAsFixed(0).replaceAllMapped(RegExp(r"(\d)(?=(\d\d)+\d$)"),(m)=>"${m[1]},")}';}
