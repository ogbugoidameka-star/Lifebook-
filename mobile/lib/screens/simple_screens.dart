import 'package:flutter/material.dart';
import '../config.dart';
class DiscoverScreen extends StatelessWidget{const DiscoverScreen({super.key});@override Widget build(BuildContext c)=>const Center(child:Text('Discover users and public posts — feature development pending'));}
class ReelsScreen extends StatelessWidget{const ReelsScreen({super.key});@override Widget build(BuildContext c)=>const Center(child:Text('Reels/video feed — feature development pending'));}
class ChatScreen extends StatelessWidget{const ChatScreen({super.key});@override Widget build(BuildContext c)=>const Center(child:Text('Private chat — feature development pending'));}
class NotificationsScreen extends StatelessWidget{const NotificationsScreen({super.key});@override Widget build(BuildContext c)=>const Scaffold(body:Center(child:Text('Notifications — feature development pending')));}
class ProfileScreen extends StatelessWidget{const ProfileScreen({super.key});@override Widget build(BuildContext c)=>Scaffold(body:ListView(padding:const EdgeInsets.all(20),children:[
 const CircleAvatar(radius:40,child:Icon(Icons.person,size:40)),Center(child:Text(supabase.auth.currentUser?.email??'Lifebook member')),
 const SizedBox(height:20),const Text('Premium: ₦2,500/month',textAlign:TextAlign.center),const Text('Advertiser plan: ₦20,000/week',textAlign:TextAlign.center),
 const Text('Checkout requires secure payment backend setup.',textAlign:TextAlign.center),
 OutlinedButton.icon(onPressed:()async{await supabase.auth.signOut();if(c.mounted)Navigator.pushNamedAndRemoveUntil(c,'/',(_)=>false);},icon:const Icon(Icons.logout),label:const Text('Sign out'))]));}
