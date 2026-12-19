import 'package:flutter/material.dart';
import '../config.dart';
class CreatePostScreen extends StatefulWidget { const CreatePostScreen({super.key}); @override State<CreatePostScreen> createState()=>_CreateState(); }
class _CreateState extends State<CreatePostScreen>{final text=TextEditingController();bool busy=false;
 Future<void> publish()async{if(text.text.trim().isEmpty)return;setState(()=>busy=true);try{await supabase.from('posts').insert({'user_id':supabase.auth.currentUser!.id,'body':text.text.trim(),'visibility':'public'});if(mounted)Navigator.pop(context);}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Publish failed: $e')));}finally{if(mounted)setState(()=>busy=false);}}
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Create post')),body:Padding(padding:const EdgeInsets.all(20),child:Column(children:[TextField(controller:text,maxLines:8,maxLength:2000,decoration:const InputDecoration(hintText:'What’s on your mind?',border:OutlineInputBorder())),const SizedBox(height:16),SizedBox(width:double.infinity,child:FilledButton(onPressed:busy?null:publish,child:Text(busy?'Publishing…':'Publish')))])));
}
