aimport 'package:flutter/material.dart';
import '../config.dart';
import 'create_post_screen.dart';
class FeedScreen extends StatefulWidget { const FeedScreen({super.key}); @override State<FeedScreen> createState()=>_FeedState(); }
class _FeedState extends State<FeedScreen> {
 late Future<List<Map<String,dynamic>>> future;
 @override void initState(){super.initState();load();}
 void load(){future=supabase.from('posts').select('id,body,created_at,user_id').eq('visibility','public').order('created_at',ascending:false).limit(50);}
 @override Widget build(BuildContext c)=>Scaffold(floatingActionButton:FloatingActionButton(onPressed:()async{await Navigator.push(c,MaterialPageRoute(builder:(_)=>const CreatePostScreen()));setState(load);},child:const Icon(Icons.add)),
 body:RefreshIndicator(onRefresh:()async{setState(load);},child:FutureBuilder<List<Map<String,dynamic>>>(future:future,builder:(c,s){
 if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
 if(s.hasError)return ListView(children:[Padding(padding:const EdgeInsets.all(20),child:Text('Feed error: ${s.error}'))]);
 final rows=s.data??[]; if(rows.isEmpty)return ListView(children:const [SizedBox(height:100),Center(child:Text('Welcome to Lifebook! Create the first post.'))]);
 return ListView.builder(itemCount:rows.length,itemBuilder:(c,i){final p=rows[i];return Card(margin:const EdgeInsets.all(10),child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 const Text('Lifebook member',style:TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:8),Text('${p['body']}'),
 Row(children:[IconButton(onPressed:()async{try{await supabase.from('post_likes').insert({'post_id':p['id'],'user_id':supabase.auth.currentUser!.id});}catch(e){if(c.mounted)ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text('$e')));}},icon:const Icon(Icons.favorite_border)),const Text('Like')])])));});
 })));
}
