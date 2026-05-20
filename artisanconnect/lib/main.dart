import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nhost_flutter_auth/nhost_flutter_auth.dart';

import 'app.dart';
import 'di/providers.dart';
import 'firebase_options.dart';
import 'services/notification_service.dart';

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
  // Isar service initialized in background; FCM deferred until auth.
}
