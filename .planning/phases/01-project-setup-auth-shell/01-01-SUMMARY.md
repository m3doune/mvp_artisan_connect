---
phase: 01-project-setup-auth-shell
plan: 01
subsystem: infra
tags: [flutter, riverpod, nhost, firebase, google_fonts, go_router, isar, google_sign_in]

# Dependency graph
requires: []
provides:
  - Flutter project scaffold with all Phase 1 dependencies
  - Dark theme with Inter font and kelly green (#00C805) accent
  - Core utility layer (formatters, validators, exceptions)
  - Theme contract verification tests
affects: [01-02, 01-03, all subsequent plans]

# Tech tracking
tech-stack:
  added: [flutter_riverpod 3.3.1, nhost_sdk 5.8.0, nhost_flutter_auth 4.2.1, nhost_flutter_graphql 3.1.2, google_sign_in 7.2.0, firebase_core 4.9.0, firebase_messaging 16.2.2, go_router 17.2.3, isar 3.1.0+1, google_fonts 8.1.0, intl 0.20.2, flutter_svg 2.3.0, connectivity_plus 7.1.1, build_runner 2.15.0]
  patterns: [clean architecture lib/core/, dart-define for config, ProviderScope overrideWithValue for NhostClient, deferred background init after runApp]

key-files:
  created:
    - artisanconnect/pubspec.yaml
    - artisanconnect/lib/main.dart
    - artisanconnect/lib/core/constants/app_colors.dart
    - artisanconnect/lib/core/constants/app_strings.dart
    - artisanconnect/lib/core/constants/app_dimensions.dart
    - artisanconnect/lib/core/theme/app_theme.dart
    - artisanconnect/lib/core/utils/formatters.dart
    - artisanconnect/lib/core/utils/validators.dart
    - artisanconnect/lib/core/errors/app_exception.dart
    - artisanconnect/lib/core/errors/exception_handler.dart
    - artisanconnect/lib/di/providers.dart
    - artisanconnect/lib/firebase_options.dart
    - artisanconnect/test/core/theme/app_theme_test.dart
  modified:
    - artisanconnect/android/app/build.gradle.kts (minSdk 23)
    - artisanconnect/android/app/src/main/AndroidManifest.xml (permissions)
    - artisanconnect/ios/Runner/Info.plist (Firebase proxy, camera/photo descriptions)

key-decisions:
  - "Skipped isar_generator due to analyzer version conflict with flutter_riverpod + nhost_flutter_auth — will add when Isar collections are defined in later phases"
  - "Used plain TextTheme instead of GoogleFonts.interTextTheme() in AppTheme.dark to enable unit testing — GoogleFonts.inter() preload in main.dart handles runtime font loading"
  - "Created firebase_options.dart stub with TODO placeholders — to be replaced by flutterfire configure when Firebase project is set up"
  - "NhostClient imported from nhost_flutter_auth (re-exports nhost_dart), not nhost_sdk directly — NhostClient lives in nhost_dart package"

patterns-established:
  - "Core layer organization: lib/core/constants/, lib/core/theme/, lib/core/utils/, lib/core/errors/"
  - "Design tokens copied from theme.dart (repo root) into project — single source of truth"
  - "French as default language for all user-facing strings and error messages"
  - "FCFA amounts formatted with space-separated thousands using intl NumberFormat"

requirements-completed: [UI-01, UI-02, UI-03]

# Metrics
duration: 15 min
completed: 2026-05-19
---

# Phase 01 Plan 01: Project Setup + Auth Shell Foundation Summary

**Flutter project scaffold with dark theme (Inter font, kelly green #00C805), core utility layer, and 7 passing theme contract tests**

## Performance

- **Duration:** 15 min
- **Started:** 2026-05-19T21:30:00Z
- **Completed:** 2026-05-19T21:45:00Z
- **Tasks:** 4 (Task 0, Task 1, Task 2, Task 3)
- **Files modified:** 16

## Accomplishments

- Created Flutter project with android,ios platforms and installed 15+ dependencies
- Integrated complete design token system from theme.dart (colors, typography, spacing, radius, shadows, motion)
- Built full dark ThemeData with all widget themes (buttons, inputs, cards, dialogs, nav, etc.)
- Created core utilities: FCFA formatter, Senegal phone validator, French date formatter, exception hierarchy
- Established theme contract with 7 passing unit tests (UI-01, UI-02, UI-03)

## Task Commits

Each task was committed atomically:

1. **Task 1: Create Flutter project and install dependencies** - `becb3ec` (feat)
2. **Task 2: Integrate theme.dart design tokens** - `26d5ccd` (feat)
3. **Task 0: Create theme verification tests** - `9ecb9fa` (test)
4. **Task 3: Create core utilities** - `e55a5b9` (feat)

## Files Created/Modified

- `artisanconnect/pubspec.yaml` - All Phase 1 dependencies declared
- `artisanconnect/lib/main.dart` - Entry point with Firebase + Nhost + ProviderScope init
- `artisanconnect/lib/core/constants/app_colors.dart` - Color tokens (canvas, surface, ink, primary, semantic)
- `artisanconnect/lib/core/constants/app_strings.dart` - French string constants
- `artisanconnect/lib/core/constants/app_dimensions.dart` - AppSpacing + AppRadius tokens
- `artisanconnect/lib/core/theme/app_theme.dart` - Full dark ThemeData with all widget themes
- `artisanconnect/lib/core/utils/formatters.dart` - formatFCFA, formatDate, formatRelativeTime
- `artisanconnect/lib/core/utils/validators.dart` - validatePhone, validateName, validateRequired
- `artisanconnect/lib/core/errors/app_exception.dart` - Exception hierarchy
- `artisanconnect/lib/core/errors/exception_handler.dart` - Error handler + SnackBar display
- `artisanconnect/lib/di/providers.dart` - nhostClientProvider
- `artisanconnect/lib/firebase_options.dart` - Firebase config stub
- `artisanconnect/test/core/theme/app_theme_test.dart` - 7 theme contract tests

## Decisions Made

1. **Skipped isar_generator** — analyzer version conflict (isar_generator requires analyzer <8.0.0, riverpod+nhost require >=8.0.0). Will add when Isar collections are defined in later phases.
2. **Plain TextTheme over GoogleFonts.interTextTheme()** — GoogleFonts requires Flutter binding + asset loading which breaks unit tests. Using plain TextTheme with fontFamily 'Inter' in AppTextStyles; GoogleFonts.inter() preload in main.dart handles runtime loading.
3. **Firebase options stub** — Created TODO placeholder firebase_options.dart so code compiles. Will be replaced by `flutterfire configure` output when Firebase project is set up.
4. **NhostClient import from nhost_flutter_auth** — NhostClient is defined in nhost_dart, not nhost_sdk. nhost_flutter_auth re-exports nhost_dart, so importing from nhost_flutter_auth is correct.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Fixed NhostClient import path**
- **Found during:** Task 2 (theme integration)
- **Issue:** Plan specified `import 'package:nhost_sdk/nhost_sdk.dart'` but NhostClient is not exported from nhost_sdk — it's in nhost_dart (re-exported by nhost_flutter_auth)
- **Fix:** Changed import to `package:nhost_flutter_auth/nhost_flutter_auth.dart` in both providers.dart and main.dart
- **Files modified:** lib/di/providers.dart, lib/main.dart
- **Verification:** flutter analyze passes with zero issues
- **Committed in:** 26d5ccd (Task 2 commit)

**2. [Rule 3 - Blocking] Fixed NhostClient constructor signature**
- **Found during:** Task 2 (theme integration)
- **Issue:** Plan showed `NhostClient(subdomain: '...', region: '...')` but actual API requires `Subdomain(subdomain: '...', region: '...')` object
- **Fix:** Wrapped dart-define values in `Subdomain()` constructor
- **Files modified:** lib/main.dart
- **Verification:** flutter analyze passes, NhostClient compiles correctly
- **Committed in:** 26d5ccd (Task 2 commit)

**3. [Rule 1 - Bug] Fixed GoogleFonts.interTextTheme() breaking unit tests**
- **Found during:** Task 0 (theme tests)
- **Issue:** `GoogleFonts.interTextTheme()` requires Flutter binding + asset bundle, causing "Binding has not yet been initialized" errors in flutter_test
- **Fix:** Replaced `GoogleFonts.interTextTheme().copyWith(...)` with plain `const TextTheme(...)` — font loading handled by `GoogleFonts.inter()` preload in main.dart
- **Files modified:** lib/core/theme/app_theme.dart, test/core/theme/app_theme_test.dart
- **Verification:** All 7 theme tests pass
- **Committed in:** 9ecb9fa (Task 0 commit)

---

**Total deviations:** 3 auto-fixed (2 blocking, 1 bug)
**Impact on plan:** All deviations were necessary for code to compile and tests to pass. No scope creep — all fixes directly address plan implementation correctness.

## Issues Encountered

- **isar_generator dependency conflict:** isar_generator requires analyzer <8.0.0 but flutter_riverpod 3.3.1 + nhost_flutter_auth 4.2.1 require analyzer >=8.0.0. Resolved by skipping isar_generator for now (not needed until Isar collections are defined in Plan 03).
- **GoogleFonts in tests:** GoogleFonts.interTextTheme() requires asset bundle access which is not available in flutter_test. Resolved by using plain TextTheme.

## User Setup Required

**External services require manual configuration.** See user_setup in plan frontmatter for:
- Nhost subdomain/region (Nhost Dashboard)
- Google Web Client ID (Google Cloud Console)
- Firebase project + google-services.json / GoogleService-Info.plist (Firebase Console)

## Next Phase Readiness

- Flutter project compiles and analyzes cleanly — ready for Plan 02 (auth + Google sign-in)
- Design token system fully integrated — all subsequent plans can use AppColors, AppTextStyles, AppSpacing, AppTheme.dark
- Core utilities available — validators for onboarding form, formatters for FCFA display
- Theme contract tests passing — UI-01, UI-02, UI-03 verified programmatically
- **Blocker:** Firebase config files (google-services.json, GoogleService-Info.plist) not yet available — main.dart handles this gracefully with try/catch

## Self-Check: PASSED

- All 13 created files verified on disk
- All 5 commits present in git log
- 7/7 theme tests passing
- flutter analyze: No issues found

---
*Phase: 01-project-setup-auth-shell*
*Completed: 2026-05-19*
