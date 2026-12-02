// lib/core/supabase_config.dart  (Student 1)
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseKey = String.fromEnvironment('SUPABASE_ANON_KEY');
const groupCode = 'GRP02';

// Use this everywhere: supabase.from(...), supabase.auth, supabase.rpc(...)
SupabaseClient get supabase => Supabase.instance.client;
