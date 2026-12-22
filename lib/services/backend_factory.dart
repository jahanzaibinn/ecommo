import 'package:supabase_flutter/supabase_flutter.dart';

import 'local_backend.dart';
import 'resha_backend.dart';
import 'supabase_backend.dart';

/// Supabase project URL. Pass it at build time:
/// `--dart-define=SUPABASE_URL=https://xxxx.supabase.co`
const String kSupabaseUrl = String.fromEnvironment('SUPABASE_URL');

/// Supabase public key. Pass it at build time:
/// `--dart-define=SUPABASE_ANON_KEY=...`
///
/// Paste the key shown as "anon" (legacy) or "publishable" in the Supabase
/// dashboard (Project Settings -> API Keys). Both are public keys and both
/// work with this prototype.
const String kSupabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

/// Creates the backend for the app.
///
/// With both keys: connects to Supabase and uses live streams.
/// Without keys: uses the in-memory demo catalog, so the app still runs.
Future<ReshaBackend> createReshaBackend() async {
  if (kSupabaseUrl.isEmpty || kSupabaseAnonKey.isEmpty) {
    return LocalReshaBackend();
  }
  try {
    await Supabase.initialize(
      url: kSupabaseUrl,
      publishableKey: kSupabaseAnonKey,
    );
    return SupabaseReshaBackend(Supabase.instance.client);
  } catch (_) {
    // Bad keys or no network. Fall back to local data so the app still runs.
    return LocalReshaBackend();
  }
}
