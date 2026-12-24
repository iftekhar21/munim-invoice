import 'package:flutter/material.dart';import 'theme.dart';import 'login.dart';import 'invoices.dart';import 'pos.dart';import 'more.dart';
void main()=>runApp(const App());
class App extends StatelessWidget{const App({super.key});
 @override Widget build(c)=>MaterialApp(title:'Munim',theme:Munim.theme(),routes:{'/':(_)=>const Login(),'/home':(_)=>const Home()});}
class Home extends StatefulWidget{const Home({super.key});@override State<Home> createState()=>_S();}
class _S extends State<Home>{int i=0;
 @override Widget build(c)=>Scaffold(appBar:AppBar(title:Text(['Munim','Purchase Orders','More'][i])),
  body:[const Invoices(),const PurchaseOrders(),const More()][i],
  bottomNavigationBar:NavigationBar(selectedIndex:i,onDestinationSelected:(v)=>setState(()=>i=v),destinations:const[
   NavigationDestination(icon:Icon(Icons.receipt_long),label:'Invoices'),
   NavigationDestination(icon:Icon(Icons.assignment),label:'Purchase Orders'),
   NavigationDestination(icon:Icon(Icons.more_horiz),label:'More')]));}
