import 'package:flutter/material.dart';import 'api.dart';
// More: Plan & billing, Team, Settings. Local state now; wire to /business endpoints next.
class More extends StatefulWidget{const More({super.key});@override State<More> createState()=>_S();}
class _S extends State<More>{String plan='pro';int used=86;double limit=50000,variance=5,tds=2;bool dup=true;
 final team=[('You','owner')];final wa=TextEditingController(text:'91XXXXXXXXXX');
 int get cap=>{'free':30,'pro':300,'business':1500}[plan]!;
 @override Widget build(c)=>ListView(padding:const EdgeInsets.all(16),children:[
  const ListTile(title:Text('Your Business',style:TextStyle(fontWeight:FontWeight.w800,fontSize:20)),subtitle:Text('GSTIN - • Owner')),
  const Divider(),const Text('Plan & billing',style:TextStyle(fontWeight:FontWeight.w700)),
  ListTile(title:Text(plan.toUpperCase()),subtitle:Text('$used / $cap invoices this month')),
  LinearProgressIndicator(value:used/cap),
  for(final p in <(String,String,String)>[('free','Free','₹0 - 30 invoices'),('pro','Pro','₹699/mo - 300 invoices'),('business','Business','₹1,999/mo - 1,500 invoices')])
  RadioListTile<String>(value:p.$1,groupValue:plan,onChanged:Api.role=='owner'?(String? v)=>setState(()=>plan=v!):null,title:Text(p.$2),subtitle:Text(p.$3)),
  const Divider(),const Text('Team',style:TextStyle(fontWeight:FontWeight.w700)),
  for(final m in team)ListTile(title:Text(m.$1),trailing:Text(m.$2)),
  const Divider(),const Text('Settings',style:TextStyle(fontWeight:FontWeight.w700)),
  ListTile(title:const Text('Auto-approve limit'),trailing:Text(inr(limit))),
  Slider(value:limit,min:0,max:200000,divisions:20,onChanged:(v)=>setState(()=>limit=v)),
  ListTile(title:const Text('Price variance tolerance'),trailing:Text('${variance.toStringAsFixed(0)}%')),
  Slider(value:variance,min:0,max:20,divisions:20,onChanged:(v)=>setState(()=>variance=v)),
  ListTile(title:const Text('TDS rate'),trailing:Text('${tds.toStringAsFixed(0)}%')),
  Slider(value:tds,min:0,max:10,divisions:10,onChanged:(v)=>setState(()=>tds=v)),
  SwitchListTile(title:const Text('Duplicate check'),value:dup,onChanged:(v)=>setState(()=>dup=v)),
  TextField(controller:wa,decoration:const InputDecoration(labelText:'WhatsApp number for invoices')),
  const ListTile(title:Text('Zoho Books'),trailing:Text('Not connected')),
  const SizedBox(height:24),OutlinedButton(onPressed:(){Api.token=null;Navigator.pushReplacementNamed(c,'/');},child:const Text('Logout')),
 ]);}
