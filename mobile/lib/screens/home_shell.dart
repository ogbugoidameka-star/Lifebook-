import 'package:flutter/material.dart';
import 'feed_screen.dart';
import 'simple_screens.dart';
class HomeShell extends StatefulWidget { const HomeShell({super.key}); @override State<HomeShell> createState()=>_HomeState(); }
class _HomeState extends State<HomeShell> {
 int index=0; final pages=const [FeedScreen(),DiscoverScreen(),ReelsScreen(),ChatScreen(),ProfileScreen()];
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Lifebook'),actions:[IconButton(onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const NotificationsScreen())),icon:const Icon(Icons.notifications_outlined))]),
 body:pages[index],bottomNavigationBar:NavigationBar(selectedIndex:index,onDestinationSelected:(i)=>setState(()=>index=i),destinations:const [
 NavigationDestination(icon:Icon(Icons.home),label:'Feed'),NavigationDestination(icon:Icon(Icons.search),label:'Discover'),
 NavigationDestination(icon:Icon(Icons.play_circle),label:'Reels'),NavigationDestination(icon:Icon(Icons.chat),label:'Chat'),
 NavigationDestination(icon:Icon(Icons.person),label:'Profile')]));
}
