import 'package:supabase_flutter/supabase_flutter.dart';
const supabaseUrl = 'https://YOUR_PROJECT.supabase.co';
const supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
Future<void> initializeBackend() async {
  if (supabaseUrl.contains('YOUR_PROJECT') || supabaseAnonKey.contains('YOUR_SUPABASE')) {
    throw Exception('Configure Supabase credentials in lib/config.dart');
  }
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
}
SupabaseClient get supabase => Supabase.instance.client;
