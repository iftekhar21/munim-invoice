import 'package:flutter/material.dart';import 'api.dart';import 'theme.dart';
class Login extends StatefulWidget{const Login({super.key});@override State<Login> createState()=>_S();}
class _S extends State<Login>{final phone=TextEditingController(),otp=TextEditingController();bool sent=false;String? err;
 Future send()async{await Api.post('/auth/otp/send',{'phone':phone.text});setState(()=>sent=true);}
 Future verify()async{final r=await Api.post('/auth/otp/verify',{'phone':phone.text,'otp':otp.text});
  if(r['access_token']!=null){Api.token=r['access_token'];Api.role=r['role']??'owner';if(mounted)Navigator.pushReplacementNamed(context,'/home');}
  else setState(()=>err='Wrong OTP');}
 @override Widget build(c)=>Scaffold(body:SafeArea(child:Padding(padding:const EdgeInsets.all(24),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
  const SizedBox(height:48),Text('Munim',style:Theme.of(c).textTheme.displayMedium?.copyWith(color:Munim.ink,fontWeight:FontWeight.w800)),
  const Text('Har invoice, hisaab pakka.'),const SizedBox(height:40),
  TextField(controller:phone,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'Mobile number',prefixText:'+91 ')),
  if(sent)TextField(controller:otp,keyboardType:TextInputType.number,maxLength:6,decoration:const InputDecoration(labelText:'OTP')),
  if(err!=null)Text(err!,style:const TextStyle(color:Munim.brick)),
  const SizedBox(height:16),SizedBox(width:double.infinity,child:FilledButton(onPressed:sent?verify:send,child:Text(sent?'Verify':'Send OTP')))]))));}
