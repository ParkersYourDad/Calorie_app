import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/nourish_app.dart';
import 'core/config/app_config.dart';
import 'core/storage/secure_auth_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (AppConfig.hasPartialSupabaseConfig) {
    throw StateError(
      'Provide both SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY.',
    );
  }

  if (AppConfig.isSupabaseConfigured) {
    const secureStorage = FlutterSecureStorage();
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabasePublishableKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
        localStorage: SecureSessionStorage(FlutterSecureStorage()),
        pkceAsyncStorage: SecurePkceStorage(FlutterSecureStorage()),
      ),
    );
  }

  runApp(const ProviderScope(child: NourishApp()));
}
