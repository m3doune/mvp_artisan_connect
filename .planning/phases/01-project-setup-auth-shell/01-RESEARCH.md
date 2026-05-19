# Phase 1: Project Setup + Auth + Shell - Research

**Researched:** 2026-05-19
**Domain:** Flutter mobile app initialization, Nhost Auth + Google OAuth, FCM, Isar, Riverpod, GoRouter
**Confidence:** HIGH

## Summary

This phase creates the Flutter project from scratch with: Riverpod state management, Nhost Auth with Google OAuth sign-in, FCM token capture and storage, Isar local database initialization, GoRouter-based navigation with auth guards, and a 4-tab bottom navigation app shell. The app must launch in under 2 seconds.

**Primary recommendation:** Initialize only Firebase + Nhost client before `runApp()` (essential), defer FCM permission request and Isar full initialization until after the first frame renders. Use `StatefulShellRoute.indexedStack` with GoRouter for the bottom nav shell, and Riverpod `AsyncNotifier` for auth state management. Google OAuth on mobile uses `google_sign_in` package + `nhost.auth.signInIdToken()` (ID token flow), NOT the PKCE redirect flow (web-only).

## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** FCM token stored in Nhost `profiles` table only — no local caching needed (NOTF-08)
- **D-02:** Use `firebase_messaging` package directly (not Nhost SDK wrapper)
- **D-03:** Token captured after successful Google auth, before onboarding flow
- **D-04:** Token updated on each login to handle device changes
- **D-05:** State management: Riverpod (specified in AGENTS.md)
- **D-06:** Architecture: Clean architecture — `lib/core/ | data/ | domain/ | presentation/ | services/ | di/`
- **D-07:** Auth: Nhost Auth with Google OAuth provider
- **D-08:** Local cache: Isar (for future offline mode — initialized in Phase 1)
- **D-09:** HTTP/GraphQL: Nhost Flutter SDK for Hasura GraphQL access
- **D-10:** Dark-only theme — `AppTheme.dark` from `theme.dart` is the single theme
- **D-11:** Inter font family — all text styles use `AppTextStyles` from `theme.dart`
- **D-12:** Kelly green (#00C805) accent — `AppColors.primary` for all positive actions
- **D-13:** Bottom nav: 4 tabs (Home, Activity, Messages, Profile) with `BottomNavigationBarType.fixed`
- **D-14:** Haptic feedback on key interactions (toggle, accept, send, error, confirm) — UI-11
- **D-15:** Empty states with illustration + action on all list screens — UI-12
- **D-16:** Respect `MediaQuery.accessibleNavigation` for reduced motion — UI-13

### Agent's Discretion
- Onboarding screen layout and field order (phone, first name, last name, role selection) — planner to design based on DESIGN.md wireframes
- App initialization sequence (FCM init timing, Isar init, Nhost client setup) — researcher to determine best practices
- Error handling for failed Google sign-in — planner to define based on Nhost Auth error types

### Deferred Ideas (OUT OF SCOPE)
None — discussion stayed within phase scope.

## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| AUTH-01 | User can sign in with Google OAuth (Nhost Auth) | `google_sign_in` + `nhost.auth.signInIdToken()` pattern verified |
| AUTH-02 | New user completes onboarding (phone, first name, last name, role selection) | GoRouter redirect guard + onboarding route pattern |
| AUTH-03 | User role defaults to `customer` after signup | `profiles` table has `role VARCHAR DEFAULT 'customer'` — schema-ready |
| AUTH-04 | User session persists across app restarts (JWT refresh) | Nhost SDK auto-manages refresh token (30-day TTL) with `autoRefreshToken: true` |
| NOTF-08 | FCM token stored in profiles, updated on each login | `profiles.fcm_token` column exists; `firebase_messaging.getToken()` + GraphQL mutation |
| UI-01 | Dark-only theme (no light mode) | `theme.dart` provides `AppTheme.dark` — single theme, drop-in ready |
| UI-02 | Inter font family throughout | `AppTextStyles` all use `fontFamily: 'Inter'` — requires `google_fonts` or asset bundling |
| UI-03 | Kelly green (#00C805) accent for positive actions | `AppColors.primary` = `#00C805` — used in all widget themes in `theme.dart` |
| UI-04 | Bottom navigation (4 tabs: Home, Activity, Messages, Profile) | GoRouter `StatefulShellRoute.indexedStack` + `BottomNavigationBar` pattern |
| UI-11 | Haptic feedback on key interactions | `HapticFeedback` class (Flutter built-in) — no external dependency |
| UI-12 | Empty states with illustration + action on all list screens | Custom widget pattern — see DESIGN.md wireframes |
| UI-13 | Respect `MediaQuery.accessibleNavigation` for reduced motion | `MediaQuery.accessibleNavigation` check — disable complex animations |

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Google OAuth sign-in | Browser / Client | API / Backend | `google_sign_in` runs on device; Nhost Auth validates ID token server-side |
| Session persistence (JWT refresh) | Browser / Client | — | Nhost SDK manages token refresh automatically in-memory + local storage |
| FCM token capture | Browser / Client | Database / Storage | `firebase_messaging` on device; token written to Nhost `profiles` via GraphQL |
| Isar local cache | Browser / Client | — | Purely local NoSQL database, no server component |
| Onboarding flow | Browser / Client | API / Backend | UI on device; profile creation mutation to Nhost |
| Bottom navigation shell | Browser / Client | — | Pure UI state management via GoRouter + Riverpod |
| Auth routing guards | Browser / Client | — | GoRouter `redirect` reads Riverpod auth state |

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| `flutter_riverpod` | 3.3.1 | State management + DI | Latest stable v3, compile-time safe, no BuildContext dependency, async-first |
| `nhost_flutter_auth` | 4.2.1 | Nhost auth state provider | Official Nhost Flutter package, wraps `nhost_sdk` auth with Riverpod providers |
| `nhost_sdk` | 5.8.0 | Nhost client (auth + GraphQL) | Core SDK — handles JWT, refresh tokens, GraphQL requests |
| `nhost_flutter_graphql` | 3.1.2 | Nhost GraphQL integration | Official GraphQL adapter for Flutter |
| `google_sign_in` | 7.2.0 | Native Google OAuth | Official Google plugin — uses native Google Sign-In (not WebView), compliant with Google Play policy |
| `firebase_core` | 4.9.0 | Firebase initialization | Required for FCM — initializes Firebase app |
| `firebase_messaging` | 16.2.2 | FCM push notifications | Official Firebase messaging — token generation, background handlers |
| `go_router` | 17.2.3 | Declarative routing | Official Flutter routing package — auth guards, deep linking, `StatefulShellRoute` |
| `isar` | 3.1.0+1 | Local NoSQL database | Fast, async, fully typed — chosen in AGENTS.md |
| `isar_flutter_libs` | 3.1.0+1 | Isar native libraries | Required native bindings for Isar |
| `path_provider` | latest | Directory paths | Required by Isar for database directory |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| `google_fonts` | latest | Inter font loading | If not bundling Inter as asset — loads from Google Fonts CDN |
| `flutter_svg` | latest | SVG illustrations | For empty state illustrations in SVG format |
| `intl` | latest | Date/number formatting | FCFA formatting, date display |
| `connectivity_plus` | latest | Network status | For offline detection (future phases) |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| `google_sign_in` + `signInIdToken` | `flutter_web_auth_2` + PKCE redirect | PKCE redirect works on web but is complex on mobile; `google_sign_in` is the standard for native Google auth |
| `go_router` | AutoRoute, Beamer | GoRouter is the official Flutter routing package, best ecosystem support |
| `google_fonts` (Inter) | Bundle Inter as asset | Bundling adds ~200KB to APK but works offline; `google_fonts` requires network on first load |

**Installation:**
```bash
flutter create artisanconnect --org com.artisanconnect --platforms android,ios
cd artisanconnect

# Core dependencies
flutter pub add flutter_riverpod nhost_flutter_auth nhost_sdk nhost_flutter_graphql
flutter pub add google_sign_in firebase_core firebase_messaging go_router
flutter pub add isar isar_flutter_libs path_provider
flutter pub add -d isar_generator build_runner

# Supporting
flutter pub add google_fonts flutter_svg intl connectivity_plus
```

## Architecture Patterns

### System Architecture Diagram

```
┌─────────────────────────────────────────────────────────┐
│                    Flutter App                           │
│                                                         │
│  ┌─────────────┐  ┌──────────────┐  ┌────────────────┐ │
│  │  Auth Screen │  │  Onboarding  │  │  App Shell     │ │
│  │  (Google)    │  │  (new user)  │  │  (4-tab nav)   │ │
│  └──────┬──────┘  └──────┬───────┘  └───────┬────────┘ │
│         │                │                   │          │
│  ┌──────┴────────────────┴───────────────────┴───────┐  │
│  │              Riverpod Providers                    │  │
│  │  authProvider │ profileProvider │ navProvider     │  │
│  └──────────────────────┬────────────────────────────┘  │
│         │               │               │               │
│  ┌──────┴──────┐ ┌──────┴──────┐ ┌──────┴──────────┐   │
│  │  Nhost SDK  │ │  Isar DB    │ │  FCM Messaging  │   │
│  │  (Auth +    │ │  (local     │ │  (token →       │   │
│  │   GraphQL)  │ │   cache)    │ │   profiles)     │   │
│  └──────┬──────┘ └─────────────┘ └──────┬──────────┘   │
└─────────┼───────────────────────────────┼───────────────┘
          │                               │
          ▼                               ▼
┌─────────────────────┐     ┌─────────────────────────────┐
│  Nhost (BaaS)       │     │  FCM (Google)               │
│  Auth + Hasura GQL  │     │  Push notification delivery │
│  profiles table     │     └─────────────────────────────┘
└─────────────────────┘
```

### Recommended Project Structure

Matches PRD.md section 2.5 exactly:

```
lib/
├── main.dart                          # Entry point + initialization
├── core/
│   ├── constants/
│   │   ├── app_colors.dart            # Re-exports from theme.dart
│   │   ├── app_strings.dart           # French string constants
│   │   └── app_dimensions.dart        # Spacing, touch targets
│   ├── theme/
│   │   └── app_theme.dart             # Re-exports AppTheme from theme.dart
│   ├── utils/
│   │   ├── formatters.dart            # FCFA formatting, date formatting
│   │   └── validators.dart            # Phone, name validation
│   └── errors/
│       ├── app_exception.dart         # Custom exception types
│       └── exception_handler.dart     # Global error handler
├── data/
│   ├── datasources/
│   │   ├── remote/
│   │   │   ├── graphql_client.dart    # Nhost GraphQL client wrapper
│   │   │   └── auth_remote_datasource.dart  # Google sign-in + Nhost auth
│   │   └── local/
│   │       └── isar_datasource.dart   # Isar database operations
│   ├── models/
│   │   ├── profile_model.dart         # Profile entity (JSON + GraphQL)
│   │   └── onboarding_input.dart      # Onboarding form data
│   └── repositories/
│       ├── auth_repository_impl.dart  # Auth repo implementation
│       └── profile_repository_impl.dart # Profile repo implementation
├── domain/
│   ├── entities/
│   │   ├── user.dart                  # Domain user entity
│   │   └── user_role.dart             # customer | artisan enum
│   ├── repositories/
│   │   ├── auth_repository.dart       # Auth interface
│   │   └── profile_repository.dart    # Profile interface
│   └── usecases/
│       ├── sign_in_with_google.dart   # Auth usecase
│       ├── complete_onboarding.dart   # Onboarding usecase
│       └── store_fcm_token.dart       # FCM token storage usecase
├── presentation/
│   ├── common/
│   │   ├── empty_state.dart           # Reusable empty state widget (UI-12)
│   │   └── haptic_mixin.dart          # Haptic feedback helper (UI-11)
│   ├── screens/
│   │   ├── auth/
│   │   │   ├── sign_in_screen.dart    # Google sign-in button
│   │   │   └── onboarding_screen.dart # Phone, name, role selection
│   │   └── shell/
│   │       ├── app_shell.dart         # Bottom nav scaffold
│   │       ├── home_screen.dart       # Home tab (empty state)
│   │       ├── activity_screen.dart   # Activity tab (empty state)
│   │       ├── messages_screen.dart   # Messages tab (empty state)
│   │       └── profile_screen.dart    # Profile tab (empty state)
│   └── widgets/
│       ├── primary_button.dart        # Green pill button
│       └── input_field.dart           # Styled text input
├── services/
│   ├── auth_service.dart              # Google Auth + Nhost session
│   ├── notification_service.dart      # FCM setup + token management
│   └── isar_service.dart              # Isar initialization + access
├── di/
│   ├── providers.dart                 # All Riverpod providers
│   ├── auth_providers.dart            # Auth-specific providers
│   └── nav_providers.dart             # Navigation providers
└── app.dart                           # MaterialApp.router + GoRouter
```

### Pattern 1: Auth-Guarded Routing with GoRouter + Riverpod

**What:** GoRouter `redirect` function reads Riverpod auth state to control navigation flow.

**When to use:** Every Flutter app with authentication — the standard pattern for auth routing.

**Example:**
```dart
// di/nav_providers.dart
@riverpod
GoRouter appRouter(Ref ref) {
  final authState = ref.watch(authStateProvider);
  final profileState = ref.watch(profileStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: _RouterRefreshNotifier(ref),
    redirect: (context, state) {
      final isLoading = authState.isLoading;
      final isAuthenticated = authState.valueOrNull?.isAuthenticated ?? false;
      final hasProfile = profileState.valueOrNull?.hasCompletedOnboarding ?? false;

      final location = state.matchedLocation;

      // Loading → stay on splash
      if (isLoading) {
        return location == '/splash' ? null : '/splash';
      }

      // Not authenticated → sign in
      if (!isAuthenticated) {
        return location == '/sign-in' ? null : '/sign-in';
      }

      // Authenticated but no profile → onboarding
      if (!hasProfile) {
        return location == '/onboarding' ? null : '/onboarding';
      }

      // Authenticated + profile → app shell
      if (location == '/sign-in' || location == '/onboarding' || location == '/splash') {
        return '/home';
      }

      return null; // No redirect needed
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/sign-in', builder: (_, __) => const SignInScreen()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (_, __) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/activity', builder: (_, __) => const ActivityScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/messages', builder: (_, __) => const MessagesScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen())]),
        ],
      ),
    ],
  );
}
```

### Pattern 2: Google OAuth via ID Token (Mobile)

**What:** Use `google_sign_in` to get a Google ID token, then exchange it with Nhost Auth via `signInIdToken()`.

**When to use:** Mobile Flutter apps using Nhost Auth with Google OAuth. This is the mobile pattern — the PKCE redirect flow is for web only.

**Example:**
```dart
// services/auth_service.dart
import 'package:google_sign_in/google_sign_in.dart';
import 'package:nhost_sdk/nhost_sdk.dart';

class AuthService {
  final NhostClient nhost;

  AuthService({required this.nhost});

  Future<User?> signInWithGoogle() async {
    // Initialize Google Sign-In
    final googleSignIn = GoogleSignIn.instance;
    await googleSignIn.initialize(
      serverClientId: 'YOUR_WEB_CLIENT_ID.apps.googleusercontent.com',
    );

    // Trigger Google sign-in
    final googleUser = await googleSignIn.authenticate();
    if (googleUser == null) {
      throw AuthException('Google sign-in cancelled');
    }

    // Get ID token
    final idToken = googleUser.authentication.idToken;
    if (idToken == null) {
      throw AuthException('No ID token from Google');
    }

    // Exchange with Nhost Auth
    final response = await nhost.auth.signInIdToken(
      provider: 'google',
      idToken: idToken,
    );

    if (response.error != null) {
      throw AuthException(response.error!.message);
    }

    return response.user;
  }

  Future<void> signOut() async {
    await nhost.auth.signOut();
    await GoogleSignIn.instance.signOut();
  }
}
```

### Pattern 3: FCM Token Capture + Storage

**What:** After successful Google auth, request notification permission, get FCM token, and store it in Nhost `profiles` table via GraphQL mutation.

**When to use:** After sign-in, before onboarding (per D-03).

**Example:**
```dart
// services/notification_service.dart
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:nhost_sdk/nhost_sdk.dart';

class NotificationService {
  final NhostClient nhost;

  NotificationService({required this.nhost});

  Future<void> initialize() async {
    // Request permission (required for Android 13+ and iOS)
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // Get FCM token
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await _storeFcmToken(token);
      }

      // Listen for token refresh
      FirebaseMessaging.instance.onTokenRefresh.listen(_storeFcmToken);
    }
  }

  Future<void> _storeFcmToken(String token) async {
    final userId = nhost.auth.currentUser?.id;
    if (userId == null) return;

    await nhost.graphql.request('''
      mutation UpdateFcmToken(\$userId: uuid!, \$token: String!) {
        update_profiles(
          where: { user_id: { _eq: \$userId } }
          _data: { fcm_token: \$token }
        ) {
          affected_rows
        }
      }
    ''', variables: {'userId': userId, 'token': token});
  }
}
```

### Pattern 4: Optimized App Startup (< 2 seconds)

**What:** Separate essential initialization (before `runApp`) from background initialization (after first frame).

**When to use:** Every Flutter app targeting fast cold start.

**Example:**
```dart
// main.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ESSENTIAL: must complete before runApp (~400ms total)
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Nhost client (sync, no network call)
  final nhost = NhostClient(
    subdomain: 'YOUR_SUBDOMAIN',
    region: 'eu-central-1',
    // autoRefreshToken: true, // enabled by default
  );

  runApp(
    ProviderScope(
      overrides: [nhostClientProvider.overrideWithValue(nhost)],
      child: const ArtisanConnectApp(),
    ),
  );

  // BACKGROUND: initialize after UI is visible
  _initializeBackgroundServices(nhost);
}

Future<void> _initializeBackgroundServices(NhostClient nhost) async {
  // Isar initialization (async, doesn't block UI)
  final isarService = IsarService();
  await isarService.initialize();

  // FCM permission request (shows system dialog, non-blocking)
  final notificationService = NotificationService(nhost: nhost);
  // Defer until user is authenticated (don't ask on splash)
}
```

### Pattern 5: Isar Initialization

**What:** Initialize Isar database with schema definitions, store the instance in a Riverpod provider.

**When to use:** App startup, after `runApp()` for non-blocking initialization.

**Example:**
```dart
// services/isar_service.dart
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

// Define collections (schemas) here — minimal for Phase 1
part 'isar_service.g.dart';

@collection
class CachedCategory {
  Id id = Isar.autoIncrement;
  late String name;
  late String slug;
  late String icon;
}

@collection
class CachedZone {
  Id id = Isar.autoIncrement;
  late String name;
  late String type;
}

class IsarService {
  late Isar _isar;

  Future<void> initialize() async {
    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.openAsync(
      schemas: [CachedCategorySchema, CachedZoneSchema],
      directory: dir.path,
      name: 'artisanconnect',
    );
  }

  Isar get instance => _isar;
}

// Riverpod provider
final isarServiceProvider = Provider<IsarService>((ref) {
  final service = IsarService();
  // initialize() called in background after runApp
  return service;
});
```

### Anti-Patterns to Avoid

- **Blocking `runApp()` on FCM permission:** The `requestPermission()` call shows a system dialog. If done before `runApp()`, the user sees a blank screen. Defer until after first frame or until auth is complete.
- **Using PKCE redirect flow for mobile Google OAuth:** Nhost's `signInProviderURL()` + redirect is for web. On mobile, use `google_sign_in` + `signInIdToken()`. Google blocks WebView-based OAuth (Error 403: disallowed_useragent).
- **Initializing Isar synchronously before `runApp()`:** `Isar.openAsync()` is async and can take 50-200ms on first run. Do it in background.
- **Using `Navigator.push()` with GoRouter:** Mixing imperative navigation with GoRouter creates unpredictable back stack behavior. Use `context.go()` / `context.push()` exclusively.
- **Storing FCM token in local storage (Isar) as primary:** Per D-01, token goes to Nhost `profiles` table only. Local caching adds complexity with no benefit.
- **Creating `NhostClient` inside a provider's `build()`:** The client should be created once in `main()` and passed via `overrideWithValue`. Creating it in a provider causes re-initialization on hot reload and loses session state.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| JWT session management | Custom token storage + refresh logic | Nhost SDK `autoRefreshToken` (default) | Handles 15-min access token + 30-day refresh token automatically, with retry on expiry |
| Google OAuth flow | WebView + manual OAuth | `google_sign_in` + `nhost.auth.signInIdToken()` | Google blocks WebView OAuth; native SDK handles platform-specific auth correctly |
| Routing with auth guards | Manual `if/else` in `build()` | GoRouter `redirect` + Riverpod | Declarative, handles deep links, back stack, and state-driven navigation |
| Bottom nav with tab state | `PageView` + manual index tracking | `StatefulShellRoute.indexedStack` | Each tab maintains its own navigation stack, state persists across tab switches |
| Async state (loading/error/data) | Manual `isLoading`, `hasError` booleans | Riverpod `AsyncValue` | Built-in loading/error/data states, `copyWithPrevious` preserves UI during refresh |
| Form validation | Manual regex + error state | `Form` + `TextFormField` with `validator` | Built-in Flutter form validation, integrates with focus management |

**Key insight:** Nhost SDK already handles the hardest parts of auth (token refresh, session persistence, GraphQL auth headers). Don't duplicate this logic.

## Runtime State Inventory

> This is a greenfield phase — no existing code or runtime state to migrate.

| Category | Items Found | Action Required |
|----------|-------------|------------------|
| Stored data | None — no database exists yet | N/A |
| Live service config | None — Nhost project not yet connected | Planner must document subdomain, region, Google OAuth client IDs |
| OS-registered state | None | N/A |
| Secrets/env vars | None — `.env` not created | Planner should define how Nhost subdomain/region and Google client IDs are stored (`.env` + `flutter_dotenv` or hardcoded for MVP) |
| Build artifacts | None | N/A |

## Common Pitfalls

### Pitfall 1: Google OAuth Fails with "disallowed_useragent"
**What goes wrong:** Google blocks sign-in when using WebView instead of native browser.
**Why it happens:** Google's OAuth policy requires Chrome Custom Tabs (Android) or ASWebAuthenticationSession (iOS), not embedded WebViews.
**How to avoid:** Use `google_sign_in` package (v7.x) which uses native auth flows. Never use `flutter_webview` or similar for Google OAuth.
**Warning signs:** `AuthException` with "disallowed_useragent" or 403 error during sign-in.

### Pitfall 2: FCM Token is Null on First Launch
**What goes wrong:** `FirebaseMessaging.instance.getToken()` returns null immediately after initialization.
**Why it happens:** FCM SDK needs time to register with Google Play Services (Android) or APNs (iOS). The token may not be available instantly.
**How to avoid:** Use `onTokenRefresh` stream listener in addition to `getToken()`. The stream fires when the token is ready. Also, on iOS, check `getAPNSToken()` is not null before calling `getToken()`.
**Warning signs:** `getToken()` returns null; `onTokenRefresh` eventually fires with the token.

### Pitfall 3: Android 13+ Notifications Silently Fail
**What goes wrong:** Push notifications don't appear on Android 13+ devices.
**Why it happens:** Android 13 requires runtime `POST_NOTIFICATIONS` permission. Without it, FCM messages are received but not displayed.
**How to avoid:** Call `FirebaseMessaging.instance.requestPermission()` and check `authorizationStatus`. On Android 13+, `denied` means the user hasn't granted permission yet (not that they explicitly denied).
**Warning signs:** Notifications work on Android 12 and below but not on Android 13+.

### Pitfall 4: GoRouter Redirect Infinite Loop
**What goes wrong:** App stuck in redirect loop between `/splash` and `/sign-in`.
**Why it happens:** Auth state is `loading` → redirect to `/splash` → auth state changes → redirect to `/sign-in` → auth state changes again.
**How to avoid:** Use a single `AsyncValue` for auth state. Only redirect when `isLoading` is false. Use `refreshListenable` to notify GoRouter of state changes.
**Warning signs:** App appears frozen on splash screen; console shows rapid redirect calls.

### Pitfall 5: Isar Schema Mismatch After Code Changes
**What goes wrong:** `Isar.openAsync()` throws schema version error after adding/removing collection fields.
**Why it happens:** Isar stores schema version in the database file. Changing `@collection` class definitions without migration causes mismatch.
**How to avoid:** Run `dart run build_runner build` after any `@collection` change. For Phase 1, keep schemas minimal — add fields in later phases with proper migration.
**Warning signs:** `IsarError` with "schema version mismatch" or "collection not found".

### Pitfall 6: Nhost Session Lost on App Restart
**What goes wrong:** User must sign in again after closing and reopening the app.
**Why it happens:** Nhost SDK stores refresh token in platform storage (SharedPreferences on Android, Keychain on iOS). If `clientStorage` is not configured or the storage is cleared, session is lost.
**How to avoid:** Nhost SDK defaults to persistent storage. Verify `autoSignIn: true` (default) is not disabled. Test by killing and reopening the app.
**Warning signs:** `nhost.auth.currentUser` is null after app restart despite previous successful sign-in.

## Code Examples

### Google Sign-In Button Widget
```dart
// presentation/screens/auth/sign_in_screen.dart
class SignInScreen extends ConsumerWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPaddingH),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // App logo / title
                Text('ArtisanConnect', style: AppTextStyles.display2),
                const SizedBox(height: AppSpacing.xxl),
                Text(
                  'Trouvez un artisan vérifié à Dakar',
                  style: AppTextStyles.body.copyWith(color: AppColors.inkMuted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xxxl),
                // Google Sign-In button
                authState.when(
                  loading: () => const CircularProgressIndicator(color: AppColors.primary),
                  error: (e, _) => Column(
                    children: [
                      Text('Erreur: $e', style: AppTextStyles.caption.copyWith(color: AppColors.danger)),
                      const SizedBox(height: AppSpacing.sm),
                      _GoogleSignInButton(onPressed: () => ref.read(authNotifierProvider.notifier().signInWithGoogle())),
                    ],
                  ),
                  data: (_) => const SizedBox.shrink(), // Should not happen on this screen
                ),
                if (!authState.isLoading) ...[
                  _GoogleSignInButton(
                    onPressed: () => ref.read(authNotifierProvider.notifier().signInWithGoogle()),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleSignInButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _GoogleSignInButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.login),
      label: const Text('Continuer avec Google'),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 48),
        side: const BorderSide(color: AppColors.border),
      ),
    );
  }
}
```

### Haptic Feedback Helper (UI-11)
```dart
// presentation/common/haptic_mixin.dart
import 'package:flutter/services.dart';

class HapticFeedbackHelper {
  HapticFeedbackHelper._();

  static void toggle() => HapticFeedback.mediumImpact();
  static void accept() => HapticFeedback.lightImpact();
  static void send() => HapticFeedback.selectionClick();
  static void error() => HapticFeedback.heavyImpact();
  static void confirm() => HapticFeedback.vibrate(const [50, 50, 50]);

  // Respect reduced motion (UI-13)
  static void conditional(Function() feedback, BuildContext context) {
    if (!MediaQuery.accessibleNavigationOf(context)) {
      feedback();
    }
  }
}
```

### Empty State Widget (UI-12)
```dart
// presentation/common/empty_state.dart
class EmptyState extends StatelessWidget {
  final String illustration; // Asset path or icon data
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.illustration,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Illustration placeholder — replace with SVG in implementation
            Icon(Icons.inbox_outlined, size: 64, color: AppColors.inkMuted),
            const SizedBox(height: AppSpacing.lg),
            Text(title, style: AppTextStyles.headline, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.xs),
            Text(subtitle, style: AppTextStyles.body.copyWith(color: AppColors.inkMuted), textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `Provider` + `ChangeNotifier` | Riverpod 3.x with `AsyncNotifier` | Riverpod 2.0+ (2022) | Compile-time safety, no BuildContext needed, built-in async state |
| `Navigator` + manual routing | GoRouter with `StatefulShellRoute` | GoRouter 8.0+ (2023) | URL-based routing, deep linking, declarative auth guards |
| `google_sign_in` v5.x (deprecated API) | `google_sign_in` v7.x (`GoogleSignIn.instance`) | v7.0 (2024) | New instance-based API, better type safety, stream-based auth events |
| Isar `open()` (sync) | `Isar.openAsync()` | Isar 3.0+ | Non-blocking database initialization, better for app startup |
| Manual JWT storage + refresh | Nhost SDK `autoRefreshToken` | Nhost v2+ | Zero-config session management, automatic token refresh |

**Deprecated/outdated:**
- `nhost_flutter` (v1): Replaced by separate `nhost_flutter_auth` and `nhost_flutter_graphql` packages
- `google_sign_in` v6.x `GoogleSignIn()` constructor: Use `GoogleSignIn.instance` singleton in v7.x
- `firebase_messaging` < 14.x: Does not support Android 13+ `POST_NOTIFICATIONS` permission properly
- `Isar.open()` sync method: Use `openAsync()` for non-blocking initialization

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Nhost project subdomain and region are known and configured | Standard Stack, Code Examples | App cannot connect to backend — blocks all functionality |
| A2 | Google OAuth client ID (Web Client ID) is configured in Google Cloud Console | Code Examples, Pitfall 1 | Google sign-in fails — blocks AUTH-01 |
| A3 | Firebase project is set up with `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) | Standard Stack | FCM initialization fails — blocks NOTF-08 |
| A4 | Inter font is available via `google_fonts` package or bundled as asset | Standard Stack | Typography renders with fallback font — minor visual issue |
| A5 | Nhost `profiles` table has an `onboarding_completed` or similar boolean column to track onboarding state | Pattern 1 | Cannot distinguish new vs returning users — blocks AUTH-02/AUTH-04 |

**Note on A5:** The current `profiles` schema (from `001_core_schema.sql`) does NOT have an `onboarding_completed` column. The planner must decide how to detect new users — options: check if `phone` is null (since onboarding collects phone), or add an `onboarding_completed` column to the schema.

## Open Questions

1. **How to detect new vs returning users?**
   - What we know: `profiles` table has `phone`, `first_name`, `last_name` as NOT NULL (except `phone`). After Google OAuth, a `profiles` row is created by Nhost trigger with default values.
   - What's unclear: Does Nhost auto-create a `profiles` row on first sign-in? If so, what are the default values for `first_name` and `last_name`? The schema says `NOT NULL` — who populates them?
   - Recommendation: Check if `profiles` row exists with non-default values. If `first_name` is empty or matches Google display name, treat as new user. **Planner should clarify this with the Nhost setup.**

2. **Where to store Nhost subdomain/region and Google client IDs?**
   - What we know: These are secrets/config values needed at runtime.
   - What's unclear: Should they use `flutter_dotenv` (`.env` file), `--dart-define` build flags, or be hardcoded for MVP?
   - Recommendation: Use `--dart-define` for MVP (no file to manage, works with CI). Planner should document the exact build command.

3. **Should FCM permission be requested immediately after sign-in or deferred?**
   - What we know: D-03 says "token captured after successful Google auth, before onboarding flow."
   - What's unclear: Requesting notification permission immediately after sign-in may feel aggressive to the user.
   - Recommendation: Request permission silently (get token without showing dialog on Android), then show the system permission dialog during onboarding with context ("ArtisanConnect will send you notifications about bookings").

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Flutter SDK | Core framework | ✓ | 3.x (installed) | — |
| Android SDK | Android build | ✓ | — | — |
| Xcode (macOS) | iOS build | [ASSUMED] | — | Cannot build iOS without macOS + Xcode |
| Nhost project | Auth + GraphQL + DB | [ASSUMED] | — | Cannot proceed without Nhost subdomain + region |
| Firebase project | FCM initialization | [ASSUMED] | — | Cannot proceed without Firebase config files |
| Google Cloud project | Google OAuth client ID | [ASSUMED] | — | Cannot proceed without Web Client ID |
| Dart 3.x | Riverpod 3.x, Isar 3.x | ✓ | 3.x (bundled with Flutter) | — |

**Missing dependencies with no fallback:**
- Nhost project credentials (subdomain, region) — must be provided by user
- Firebase project + `google-services.json` / `GoogleService-Info.plist` — must be created by user
- Google OAuth Web Client ID — must be created in Google Cloud Console

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | `flutter_test` (bundled with Flutter SDK) |
| Config file | None — uses default `flutter test` configuration |
| Quick run command | `flutter test test/presentation/screens/auth/sign_in_screen_test.dart` |
| Full suite command | `flutter test` |

### Phase Requirements → Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| AUTH-01 | Google sign-in triggers Nhost auth | Widget + mock | `flutter test test/services/auth_service_test.dart` | ❌ Wave 0 |
| AUTH-02 | New user redirected to onboarding | Widget | `flutter test test/presentation/screens/shell/app_shell_test.dart` | ❌ Wave 0 |
| AUTH-03 | Default role is `customer` | Unit | `flutter test test/domain/entities/user_test.dart` | ❌ Wave 0 |
| AUTH-04 | Session persists across restart | Integration | Manual verification (kill/reopen app) | ❌ Manual |
| NOTF-08 | FCM token stored in profiles | Unit + mock | `flutter test test/services/notification_service_test.dart` | ❌ Wave 0 |
| UI-01 | Dark theme applied | Widget | `flutter test test/core/theme/app_theme_test.dart` | ❌ Wave 0 |
| UI-04 | Bottom nav shows 4 tabs | Widget | `flutter test test/presentation/screens/shell/app_shell_test.dart` | ❌ Wave 0 |
| UI-11 | Haptic feedback on interactions | Widget | `flutter test test/presentation/common/haptic_mixin_test.dart` | ❌ Wave 0 |
| UI-12 | Empty states on all tabs | Widget | `flutter test test/presentation/common/empty_state_test.dart` | ❌ Wave 0 |
| UI-13 | Reduced motion respected | Widget | `flutter test test/presentation/common/haptic_mixin_test.dart` | ❌ Wave 0 |

### Sampling Rate
- **Per task commit:** `flutter test test/<specific_file>` (single test file)
- **Per wave merge:** `flutter test` (full suite)
- **Phase gate:** Full suite green before `/gsd-verify-work`

### Wave 0 Gaps
- [ ] `test/services/auth_service_test.dart` — covers AUTH-01
- [ ] `test/services/notification_service_test.dart` — covers NOTF-08
- [ ] `test/presentation/screens/shell/app_shell_test.dart` — covers AUTH-02, UI-04
- [ ] `test/core/theme/app_theme_test.dart` — covers UI-01
- [ ] `test/presentation/common/empty_state_test.dart` — covers UI-12
- [ ] `test/presentation/common/haptic_mixin_test.dart` — covers UI-11, UI-13
- [ ] `test/domain/entities/user_test.dart` — covers AUTH-03
- [ ] Framework install: `flutter pub add flutter_test` (already bundled) — no action needed

## Security Domain

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | yes | Nhost Auth + Google OAuth (OIDC), PKCE for web, ID token for mobile |
| V3 Session Management | yes | Nhost SDK auto-refresh (15-min JWT + 30-day refresh token) |
| V4 Access Control | yes | Hasura row-level permissions (user role-based) |
| V5 Input Validation | yes | Form validation on onboarding fields (phone, name) |
| V6 Cryptography | yes | TLS for all network calls; Nhost handles JWT signing |

### Known Threat Patterns for Nhost + Flutter

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| OAuth token interception | Information Disclosure | PKCE flow (web), native Google Sign-In (mobile) — no token exposed to app |
| FCM token leakage | Information Disclosure | Token stored in `profiles` table, not logged or cached locally |
| Replay of expired JWT | Spoofing | Nhost SDK auto-refreshes; 15-min expiry limits window |
| Onboarding data tampering | Tampering | Server-side validation via Hasura check constraints (`first_name NOT NULL`) |
| Unauthorized profile access | Elevation of Privilege | Hasura permissions: `user_id = X-Hasura-User-Id` |

## Sources

### Primary (HIGH confidence)
- Context7 `/nhost/nhost` — Nhost Auth, `signInIdToken()`, session management, NhostClient constructor params
- Context7 `/rrousselgit/riverpod` — Riverpod 3.x ProviderScope, AsyncNotifier, eager initialization patterns
- Context7 `/websites/firebase_google` — Firebase Messaging Flutter initialization, token refresh, Android 13+ permissions
- Context7 `/isar/isar` — Isar `openAsync()`, initialization, schema setup
- Nhost official docs — OAuth provider sign-in flow, ID token authentication, PKCE
- Firebase official docs — FCM Flutter get-started, client token, Android 13+ POST_NOTIFICATIONS
- pub.dev API — verified package versions for all dependencies

### Secondary (MEDIUM confidence)
- Medium article (2025-09) — Flutter cold start optimization patterns (essential vs background init)
- DEV Community (2025-01) — GoRouter `StatefulShellRoute.indexedStack` for bottom nav
- Google OAuth remediation docs — WebView OAuth blocking policy
- StackOverflow — Google OAuth WebView block (disallowed_useragent)

### Tertiary (LOW confidence)
- Medium article (2025-11) — `runApp()` async initialization patterns (not officially documented)
- Flutter GitHub PR #166918 — Engine startup latency optimization (internal Flutter detail, not app-level)

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — all versions verified via pub.dev API, patterns verified via Context7 + official docs
- Architecture: HIGH — GoRouter + Riverpod patterns are well-documented; Nhost auth flow verified via official docs
- Pitfalls: HIGH — each pitfall has a documented root cause and verified mitigation
- Environment: MEDIUM — assumes user has Nhost/Firebase/Google Cloud projects set up (must be confirmed)

**Research date:** 2026-05-19
**Valid until:** 2026-06-19 (30 days — Flutter ecosystem is stable, package versions may increment but patterns remain valid)
