import 'package:flutter/material.dart';
import 'config.dart';
import 'screens/auth_screen.dart';
import 'screens/home_shell.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try { await initializeBackend(); } catch (_) { runApp(const SetupApp()); return; }
  runApp(const LifebookApp());
}
class LifebookApp extends StatelessWidget {
  const LifebookApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    title: 'Lifebook', debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF168447)),
      scaffoldBackgroundColor: const Color(0xFFF7F9F7), useMaterial3: true),
    home: supabase.auth.currentSession == null ? const AuthScreen() : const HomeShell());
}
class SetupApp extends StatelessWidget {
  const SetupApp({super.key});
  @override Widget build(BuildContext context) => const MaterialApp(home: Scaffold(
    body: Center(child: Padding(padding: EdgeInsets.all(24), child: Text(
    'Welcome to Lifebook! Configure Supabase URL and anon key in mobile/lib/config.dart. See README.md.')))));
}
