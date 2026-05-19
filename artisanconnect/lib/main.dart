import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nhost_flutter_auth/nhost_flutter_auth.dart';

import 'core/theme/app_theme.dart';
import 'di/providers.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Preload Inter font cache so the first frame renders with Inter immediately.
  await GoogleFonts.pendingFonts([GoogleFonts.inter()]);

  // ESSENTIAL: Firebase initialization (~400ms).
  // If Firebase config is not yet set up (TODO placeholders), skip gracefully
  // so the app can still launch for UI development.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase init skipped (config not yet set up): $e');
  }

  // Initialize Nhost client (sync, no network call).
  final nhost = NhostClient(
    subdomain: Subdomain(
      subdomain: const String.fromEnvironment('NHOST_SUBDOMAIN'),
      region: const String.fromEnvironment('NHOST_REGION', defaultValue: 'eu-central-1'),
    ),
  );

  runApp(
    ProviderScope(
      overrides: [nhostClientProvider.overrideWithValue(nhost)],
      child: const ArtisanConnectApp(),
    ),
  );

  // BACKGROUND: initialize after UI is visible.
  // Isar service and FCM permission will be wired in subsequent plans.
}

class ArtisanConnectApp extends StatelessWidget {
  const ArtisanConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ArtisanConnect',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const _PlaceholderHome(),
    );
  }
}

/// Temporary placeholder screen — will be replaced by GoRouter shell in Plan 02.
class _PlaceholderHome extends StatelessWidget {
  const _PlaceholderHome();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          'ArtisanConnect',
          style: Theme.of(context).textTheme.displayLarge,
        ),
      ),
    );
  }
}
