import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://qzclybijmqaqsnigwyem.supabase.co';

const supabaseAnonKey = 'sb_publishable_itW-8iSjrxLSVfP7cmpkmw_kCX7G4a0';

Future<void> initializeBackend() async {
  if (supabaseUrl.contains('YOUR_PROJECT') ||
      supabaseAnonKey.contains('PASTE_KEY_HERE')) {
    throw Exception('Configure Supabase credentials');
  }

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );
}

SupabaseClient get supabase => Supabase.instance.client;
