import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'pkce_verifier_storage.dart';

/// The Supabase client, or null when this build has no backend configured.
///
/// `main` overrides it with `Supabase.instance.client` after initialising
/// Supabase. Only repositories in `data/` folders may use it.
final supabaseClientProvider = Provider<SupabaseClient?>((ref) => null);

/// The encrypted PKCE verifier storage given to Supabase, or null when this
/// build has no backend. `main` overrides it together with
/// [supabaseClientProvider].
final pkceVerifierStorageProvider = Provider<PkceVerifierStorage?>(
  (ref) => null,
);
