import 'package:flutter/material.dart';
import '../config.dart';
import 'home_shell.dart';
class AuthScreen extends StatefulWidget { const AuthScreen({super.key}); @override State<AuthScreen> createState()=>_AuthState(); }
class _AuthState extends State<AuthScreen> {
 final email=TextEditingController(), password=TextEditingController(); bool login=true,busy=false; String? error;
 Future<void> submit() async { setState(()=>busy=true); try {
  if(login) { await supabase.auth.signInWithPassword(email:email.text.trim(),password:password.text); }
  else { await supabase.auth.signUp(email:email.text.trim(),password:password.text); }
  if(mounted) Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const HomeShell()));
 } catch(e) { setState(()=>error=e.toString()); } finally { if(mounted)setState(()=>busy=false); } }
 @override Widget build(BuildContext c)=>Scaffold(body:SafeArea(child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:Column(
 crossAxisAlignment:CrossAxisAlignment.stretch,children:[const Icon(Icons.people_alt,size:65,color:Color(0xFF168447)),
 const Text('Lifebook',textAlign:TextAlign.center,style:TextStyle(fontSize:32,fontWeight:FontWeight.bold)),
 const Text('Connect. Share. Belong.',textAlign:TextAlign.center),const SizedBox(height:24),
 TextField(controller:email,decoration:const InputDecoration(labelText:'Email',border:OutlineInputBorder())),
 const SizedBox(height:12),TextField(controller:password,obscureText:true,decoration:const InputDecoration(labelText:'Password',border:OutlineInputBorder())),
 if(error!=null)Text(error!,style:const TextStyle(color:Colors.red)),const SizedBox(height:16),
 FilledButton(onPressed:busy?null:submit,child:Text(busy?'Please wait…':login?'Log in':'Create account')),
 TextButton(onPressed:()=>setState(()=>login=!login),child:Text(login?'Create account':'Already registered? Log in'))])))));
}
