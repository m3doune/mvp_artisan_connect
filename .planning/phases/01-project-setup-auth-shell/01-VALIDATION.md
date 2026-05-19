# Phase 1: Project Setup + Auth + Shell — Validation

**Phase:** 01-project-setup-auth-shell
**Created:** 2026-05-19
**Test Framework:** `flutter_test` (bundled with Flutter SDK)

## Test Strategy

| Req ID | Behavior | Test Type | Test File | Automated Command |
|--------|----------|-----------|-----------|-------------------|
| AUTH-01 | Google sign-in triggers Nhost auth | Unit + mock | `test/services/auth_service_test.dart` | `flutter test test/services/auth_service_test.dart` |
| AUTH-02 | New user redirected to onboarding | Widget | `test/presentation/screens/shell/app_shell_test.dart` | `flutter test test/presentation/screens/shell/app_shell_test.dart` |
| AUTH-03 | Default role is `customer` | Unit | `test/domain/entities/user_test.dart` | `flutter test test/domain/entities/user_test.dart` |
| AUTH-04 | Session persists across restart | Integration | Manual verification (kill/reopen app) | Manual |
| NOTF-08 | FCM token stored in profiles | Unit + mock | `test/services/notification_service_test.dart` | `flutter test test/services/notification_service_test.dart` |
| UI-01 | Dark theme applied | Widget | `test/core/theme/app_theme_test.dart` | `flutter test test/core/theme/app_theme_test.dart` |
| UI-02 | Inter font family | Widget | `test/core/theme/app_theme_test.dart` | `flutter test test/core/theme/app_theme_test.dart` |
| UI-03 | Kelly green accent | Widget | `test/core/theme/app_theme_test.dart` | `flutter test test/core/theme/app_theme_test.dart` |
| UI-04 | Bottom nav shows 4 tabs | Widget | `test/presentation/screens/shell/app_shell_test.dart` | `flutter test test/presentation/screens/shell/app_shell_test.dart` |
| UI-11 | Haptic feedback on interactions | Widget | `test/presentation/common/haptic_mixin_test.dart` | `flutter test test/presentation/common/haptic_mixin_test.dart` |
| UI-12 | Empty states on all tabs | Widget | `test/presentation/common/empty_state_test.dart` | `flutter test test/presentation/common/empty_state_test.dart` |
| UI-13 | Reduced motion respected | Widget | `test/presentation/common/haptic_mixin_test.dart` | `flutter test test/presentation/common/haptic_mixin_test.dart` |

## Sampling Rate

- **Per task commit:** `flutter test test/<specific_file>` (single test file)
- **Per wave merge:** `flutter test` (full suite)
- **Phase gate:** Full suite green before `/gsd-verify-work`

## Wave 0 — Test Skeleton Creation

These test files are created by plan tasks before implementation:

| Test File | Created By | Covers |
|-----------|------------|--------|
| `test/services/auth_service_test.dart` | Plan 02 Task 5 | AUTH-01 |
| `test/services/notification_service_test.dart` | Plan 02 Task 5 | NOTF-08 |
| `test/presentation/screens/shell/app_shell_test.dart` | Plan 03 Task 4 | AUTH-02, UI-04 |
| `test/core/theme/app_theme_test.dart` | Plan 01 Task 0 | UI-01, UI-02, UI-03 |
| `test/presentation/common/empty_state_test.dart` | Plan 03 Task 4 | UI-12 |
| `test/presentation/common/haptic_mixin_test.dart` | Plan 03 Task 4 | UI-11, UI-13 |
| `test/domain/entities/user_test.dart` | Plan 02 Task 5 | AUTH-03 |

## Test Architecture

### Mocking Strategy
- **NhostClient:** Use `MockNhostClient` (mocktail) — stub `auth.signInIdToken()`, `auth.currentUser`, `graphql.request()`
- **GoogleSignIn:** Use `MockGoogleSignIn` — stub `authenticate()`, return fake `GoogleSignInAccount` with `idToken`
- **FirebaseMessaging:** Use `MockFirebaseMessaging` — stub `getToken()`, `requestPermission()`
- **GoRouter:** Use `GoRouter.refreshListenable` with fake `ChangeNotifier` for redirect tests

### Test Organization
```
test/
├── domain/
│   └── entities/
│       └── user_test.dart              # UserRole enum, User.hasCompletedOnboarding
├── services/
│   ├── auth_service_test.dart          # signInWithGoogle, signOut, error handling
│   └── notification_service_test.dart  # FCM token capture, storage, refresh
├── presentation/
│   ├── common/
│   │   ├── empty_state_test.dart       # Renders icon, title, subtitle, optional action
│   │   └── haptic_mixin_test.dart      # Static methods, conditional accessibility
│   └── screens/
│       └── shell/
│           └── app_shell_test.dart     # 4 tabs, active/inactive states, redirect logic
└── core/
    └── theme/
        └── app_theme_test.dart         # Dark theme, Inter font, green accent
```
