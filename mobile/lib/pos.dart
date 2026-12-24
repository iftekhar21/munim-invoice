import 'package:flutter/material.dart';import 'api.dart';
// PO list/add: backend import via CSV today (app.po_import); screen keeps shape ready for /purchase-orders API.
class PurchaseOrders extends StatelessWidget{const PurchaseOrders({super.key});
 @override Widget build(c)=>ListView(padding:const EdgeInsets.all(16),children:[
  const Text('Purchase Orders',style:TextStyle(fontWeight:FontWeight.w800,fontSize:20)),
  const SizedBox(height:8),const Text('Import POs from Excel/CSV, or add one here. Invoices match against these.'),
  const SizedBox(height:16),
  for(final po in [('PO-1001','Steel Rod 12mm',118000),('PO-1002','Packing Box Large',59000)])
    ListTile(title:Text(po.$1),subtitle:Text(po.$2),trailing:Text(inr(po.$3))),
 ]);}
