# Plan Check: Phase 1 — Project Setup + Auth + Shell (Re-Review)

**Verified:** 2026-05-19 (Revision 2)
**Plans verified:** 3 (01-01, 01-02, 01-03)
**Status:** VERIFICATION PASSED — 0 blocker(s), 3 warning(s)

---

## Previous Issues Resolution

All 6 issues from the first review have been resolved:

| # | Previous Issue | Status | Evidence |
|---|---------------|--------|----------|
| 1 | BLOCKER: VALIDATION.md not found | ✅ RESOLVED | `01-VALIDATION.md` exists (71 lines) with test strategy, Wave 0 mapping, test architecture, mocking strategy |
| 2 | BLOCKER: Unresolved open questions in RESEARCH.md | ✅ RESOLVED | Section heading is `## Open Questions (RESOLVED)` (line 742). All 3 questions have inline RESOLVED markers with plan task refs |
| 3 | BLOCKER: No test file creation tasks | ✅ RESOLVED | 7 test files created across 3 plans: Plan 01 Task 0 (1), Plan 02 Task 5 (3), Plan 03 Task 4 (3) |
| 4 | WARNING: Plan 01-02 scope | ⚠️ ACCEPTED | Now 5 tasks (was 4 + 1 test task). Test task is lightweight skeleton creation — acceptable |
| 5 | WARNING: Plan 01-01 scope | ⚠️ ACCEPTED | 4 tasks, 13 files — acceptable for greenfield scaffolding |
| 6 | WARNING: google_fonts ambiguity | ✅ RESOLVED | Plan 01 Task 2 definitively picks `google_fonts` package with `GoogleFonts.inter()` preload in main.dart |

---

## Dimension 1: Requirement Coverage

| Requirement | Description | Plans | Tasks | Status |
|-------------|-------------|-------|-------|--------|
| AUTH-01 | Google OAuth sign-in | 01-02 | Task 2 (auth_remote_datasource), Task 3 (auth_service), Task 5 (test) | COVERED |
| AUTH-02 | New user onboarding | 01-02 | Task 1 (User entity), Task 4 (GoRouter redirect) | COVERED |
| AUTH-03 | Default role = customer | 01-02 | Task 1 (UserRole enum), Task 5 (user_test) | COVERED |
| AUTH-04 | Session persistence | 01-02 | Task 3 (Nhost auto-refresh), Task 4 (authStateProvider) | COVERED |
| NOTF-08 | FCM token stored in profiles | 01-02 | Task 3 (notification_service), Task 5 (test) | COVERED |
| UI-01 | Dark-only theme | 01-01 | Task 2 (AppTheme.dark), Task 0 (test) | COVERED |
| UI-02 | Inter font family | 01-01 | Task 2 (google_fonts / fontFamily) | COVERED |
| UI-03 | Kelly green accent | 01-01 | Task 2 (AppColors.primary) | COVERED |
| UI-04 | Bottom nav 4 tabs | 01-03 | Task 3 (app_shell.dart), Task 4 (test) | COVERED |
| UI-11 | Haptic feedback | 01-03 | Task 1 (haptic_mixin.dart), Task 4 (test) | COVERED |
| UI-12 | Empty states | 01-03 | Task 1 (empty_state.dart), Task 3 (all 4 screens), Task 4 (test) | COVERED |
| UI-13 | Reduced motion | 01-03 | Task 1 (haptic_mixin.conditional) | COVERED |

**Result: PASS** — All 12 phase requirements have covering tasks across the 3 plans. Frontmatter `requirements` fields are complete: Plan 01: [UI-01, UI-02, UI-03], Plan 02: [AUTH-01, AUTH-02, AUTH-03, AUTH-04, NOTF-08], Plan 03: [UI-04, UI-11, UI-12, UI-13].

---

## Dimension 2: Task Completeness

| Plan | Task | Files | Action | Verify | Done | Status |
|------|------|-------|--------|--------|------|--------|
| 01-01 | 0 | ✅ | ✅ | ✅ automated + source | ✅ | Valid |
| 01-01 | 1 | ✅ | ✅ | ✅ automated | ✅ | Valid |
| 01-01 | 2 | ✅ | ✅ | ✅ automated + source | ✅ | Valid |
| 01-01 | 3 | ✅ | ✅ | ✅ automated + source | ✅ | Valid |
| 01-02 | 1 | ✅ | ✅ | ✅ automated + source | ✅ | Valid |
| 01-02 | 2 | ✅ | ✅ | ✅ automated + source | ✅ | Valid |
| 01-02 | 3 | ✅ | ✅ | ✅ automated + source | ✅ | Valid |
| 01-02 | 4 | ✅ | ✅ | ✅ automated + source | ✅ | Valid |
| 01-02 | 5 | ✅ | ✅ | ✅ automated + source | ✅ | Valid |
| 01-03 | 1 | ✅ | ✅ | ✅ automated + source | ✅ | Valid |
| 01-03 | 2 | ✅ | ✅ | ✅ automated + source | ✅ | Valid |
| 01-03 | 3 | ✅ | ✅ | ✅ automated + source | ✅ | Valid |
| 01-03 | 4 | ✅ | ✅ | ✅ automated + source | ✅ | Valid |

**Result: PASS** — All 13 tasks across 3 plans have required `<files>`, `<action>`, `<verify>`, and `<done>` elements. Verify blocks include both `<automated>` commands and `<source>` checks.

---

## Dimension 3: Dependency Correctness

| Plan | Wave | depends_on | Valid? |
|------|------|------------|--------|
| 01-01 | 1 | [] | ✅ No deps — Wave 1 correct |
| 01-02 | 2 | ["01"] | ✅ Depends on 01 (exists) — Wave 2 correct |
| 01-03 | 3 | ["02"] | ✅ Depends on 02 (exists) — Wave 3 correct |

- No cycles detected
- No missing references
- No forward references
- Wave assignments consistent with dependency graph

**Result: PASS**

---

## Dimension 4: Key Links Planned

| Link | From | To | Via | Planned? |
|------|------|-----|-----|----------|
| Theme → main | main.dart | app_theme.dart | `theme: AppTheme.dark` | ✅ Plan 01 Task 2 |
| Deps → lib | pubspec.yaml | lib/ | import statements | ✅ Plan 01 Task 1 |
| Auth → Nhost | auth_service.dart | nhost.auth.signInIdToken | Google ID token exchange | ✅ Plan 02 Task 2/3 |
| FCM → profiles | notification_service.dart | profiles.fcm_token | GraphQL mutation update_profiles | ✅ Plan 02 Task 3 |
| Router → auth | app.dart | auth_providers.dart | GoRouter redirect reads authStateProvider | ✅ Plan 02 Task 4 |
| Sign-in → auth | sign_in_screen.dart | auth_providers.dart | authNotifierProvider.notifier.signInWithGoogle() | ✅ Plan 03 Task 2 |
| Onboarding → profile | onboarding_screen.dart | profile_repository_impl | insert_profiles_one mutation | ✅ Plan 03 Task 2 |
| Shell → nav | app_shell.dart | nav_providers.dart | StatefulShellRoute navigationShell | ✅ Plan 03 Task 3 |

**Result: PASS** — All 8 key links have explicit wiring described in task actions with pattern matching in must_haves.

---

## Dimension 5: Scope Sanity

| Plan | Tasks | Files | Assessment |
|------|-------|-------|------------|
| 01-01 | 4 | 13 | ⚠️ Borderline — 4 tasks at upper limit, 13 files above 8-file target but acceptable for greenfield setup |
| 01-02 | 5 | 24 | ⚠️ Above target — 5 tasks exceeds 2-3 target, 24 files high. However, Task 5 (test skeletons) is lightweight file creation only. Remaining 4 tasks cover distinct architectural layers. |
| 01-03 | 4 | 15 | ⚠️ Borderline — 4 tasks at upper limit, 15 files at threshold. Task 4 (tests) is lightweight. |

**Result: WARNING** — All 3 plans are at or above the 4-task upper limit. However:
- Plan 01-01 is greenfield scaffolding — one-time setup cost is expected.
- Plan 01-02's 5th task is test skeleton creation (lightweight, no complex logic).
- Plan 01-03's 4th task is test skeleton creation (lightweight).
- The substantive implementation tasks per plan are 3-4, which is within acceptable range.

---

## Dimension 6: Verification Derivation

### Plan 01-01 must_haves
- **Truths:** All user-observable ("AppTheme.dark accessible", "AppColors.primary equals #00C805", "App launches with dark canvas") ✅
- **Artifacts:** Map to truths (pubspec → dependencies, app_theme → dark theme, app_colors → green accent) ✅
- **Key links:** Connect main.dart → app_theme.dart, pubspec → lib/ ✅

### Plan 01-02 must_haves
- **Truths:** All user-observable ("Google sign-in triggers Nhost auth", "New user redirected to onboarding", "Session persists", "FCM token stored") ✅
- **Artifacts:** Map to truths (auth_service → sign-in, notification_service → FCM, auth_providers → state, app.dart → routing) ✅
- **Key links:** Connect auth_service → signInIdToken, notification_service → profiles, app.dart → authStateProvider ✅

### Plan 01-03 must_haves
- **Truths:** All user-observable ("Sign-in screen shows button", "Onboarding collects fields", "Bottom nav shows 4 tabs", "Active tab green") ✅
- **Artifacts:** Map to truths (sign_in_screen → button, onboarding_screen → form, app_shell → bottom nav, empty_state → illustrations) ✅
- **Key links:** Connect sign_in_screen → authNotifierProvider, onboarding_screen → profile mutation, app_shell → navigationShell ✅

**Result: PASS** — All truths are user-observable, artifacts map correctly, key links cover critical wiring.

---

## Dimension 7: Context Compliance

### Locked Decisions (D-01 through D-16)

| Decision | Description | Implementing Task | Status |
|----------|-------------|-------------------|--------|
| D-01 | FCM in profiles only, no local cache | Plan 02 Task 3 | ✅ Explicitly stated |
| D-02 | firebase_messaging directly | Plan 02 Task 3 | ✅ Uses FirebaseMessaging.instance |
| D-03 | FCM after auth, before onboarding | Plan 02 Task 4 (authNotifierProvider) | ✅ Called after signInWithGoogle success |
| D-04 | Token updated on each login | Plan 02 Task 3 (onTokenRefresh listener) | ✅ |
| D-05 | Riverpod state management | All plans | ✅ flutter_riverpod in pubspec |
| D-06 | Clean architecture | All plans | ✅ lib/core\|data\|domain\|presentation\|services\|di |
| D-07 | Nhost Auth + Google OAuth | Plan 02 Task 2/3 | ✅ google_sign_in + signInIdToken |
| D-08 | Isar initialized in Phase 1 | Plan 02 Task 3 (isar_service) | ✅ |
| D-09 | Nhost Flutter SDK for GraphQL | Plan 02 Task 2 | ✅ nhost.graphql.request() |
| D-10 | Dark-only theme | Plan 01 Task 2 | ✅ AppTheme.dark single theme |
| D-11 | Inter font family | Plan 01 Task 2 | ✅ google_fonts / fontFamily: 'Inter' |
| D-12 | Kelly green accent | Plan 01 Task 2 | ✅ AppColors.primary = #00C805 |
| D-13 | Bottom nav 4 tabs, fixed type | Plan 03 Task 3 | ✅ BottomNavigationBarType.fixed |
| D-14 | Haptic feedback | Plan 03 Task 1 | ✅ HapticFeedbackHelper static methods |
| D-15 | Empty states on all screens | Plan 03 Task 1/3 | ✅ EmptyState widget + 4 screens |
| D-16 | Respect accessibleNavigation | Plan 03 Task 1 | ✅ HapticFeedbackHelper.conditional() |

### Deferred Ideas
- CONTEXT.md: "None — discussion stayed within phase scope." ✅ No scope creep detected.

### Agent's Discretion
- Onboarding layout: Planner designed phone → name → role selection ✅
- Init sequence: Essential before runApp (Firebase + Nhost), background after (Isar) ✅
- Error handling: French AuthException messages defined ✅

**Result: PASS** — All 16 locked decisions have implementing tasks. No deferred ideas included. Discretion areas handled appropriately.

---

## Dimension 7b: Scope Reduction Detection

Scanned all task actions for scope reduction language ("v1", "static for now", "placeholder", "hardcoded", "future enhancement", "skip for now", "basic version", "stub", "too complex"):

- **Plan 01 Task 2:** "Background init call deferred after runApp (placeholder for Isar service — will be wired in Plan 03)" — Valid cross-plan dependency, not scope reduction. Isar is initialized in Plan 02 Task 3. ✅
- **Plan 02 Task 2:** "Actual CRUD operations deferred to Phase 3 (search) and Phase 6 (offline mode)" — Correctly scoped to future phases per ROADMAP.md. Isar datasource is initialization-only for Phase 1. ✅
- **Plan 03 Task 3:** "This is a placeholder — Phase 3 will add category grid and search" / "Placeholder — Phase 4 will add booking list" / "Placeholder — Phase 5 will add chat list" — Empty states for Phase 1, with future phases adding real content. Correct per the phase boundary. ✅

**Result: PASS** — No scope reduction of locked decisions detected. Deferrals are to future phases, not within Phase 1.

---

## Dimension 7c: Architectural Tier Compliance

Per RESEARCH.md Architectural Responsibility Map:

| Capability | Expected Tier | Plan Task | Actual Tier | Status |
|------------|--------------|-----------|-------------|--------|
| Google OAuth sign-in | Browser / Client | Plan 02 Task 2 (auth_remote_datasource) | Browser / Client | ✅ |
| Session persistence | Browser / Client | Plan 02 Task 3/4 (Nhost SDK) | Browser / Client | ✅ |
| FCM token capture | Browser / Client | Plan 02 Task 3 (notification_service) | Browser / Client | ✅ |
| Isar local cache | Browser / Client | Plan 02 Task 3 (isar_service) | Browser / Client | ✅ |
| Onboarding flow | Browser / Client | Plan 03 Task 2 (onboarding_screen) | Browser / Client | ✅ |
| Bottom nav shell | Browser / Client | Plan 03 Task 3 (app_shell) | Browser / Client | ✅ |
| Auth routing guards | Browser / Client | Plan 02 Task 4 (nav_providers) | Browser / Client | ✅ |

**Result: PASS** — All capabilities assigned to correct tiers. No mismatches.

---

## Dimension 8: Nyquist Compliance

### Check 8e — VALIDATION.md Existence

✅ **PASS** — `01-VALIDATION.md` exists (71 lines) with test strategy, Wave 0 gaps, test architecture, and mocking strategy.

### Check 8a — Automated Verify Presence

| Task | Plan | Wave | Automated Command | Status |
|------|------|------|-------------------|--------|
| 0 | 01-01 | 1 | `flutter test test/core/theme/app_theme_test.dart` | ✅ Test command |
| 1 | 01-01 | 1 | `flutter pub get && flutter analyze` | ✅ Present |
| 2 | 01-01 | 1 | `flutter analyze lib/core/ lib/main.dart` | ✅ Present |
| 3 | 01-01 | 1 | `flutter analyze lib/core/utils/ lib/core/errors/` | ✅ Present |
| 1 | 01-02 | 2 | `flutter analyze lib/domain/` | ✅ Present |
| 2 | 01-02 | 2 | `flutter analyze lib/data/` | ✅ Present |
| 3 | 01-02 | 2 | `flutter analyze lib/services/` | ✅ Present |
| 4 | 01-02 | 2 | `flutter analyze lib/di/ lib/app.dart` | ✅ Present |
| 5 | 01-02 | 2 | `flutter test test/domain/entities/user_test.dart test/services/auth_service_test.dart test/services/notification_service_test.dart` | ✅ Test command |
| 1 | 01-03 | 3 | `flutter analyze lib/presentation/common/ lib/presentation/widgets/` | ✅ Present |
| 2 | 01-03 | 3 | `flutter analyze lib/presentation/screens/auth/` | ✅ Present |
| 3 | 01-03 | 3 | `flutter analyze lib/presentation/screens/shell/` | ✅ Present |
| 4 | 01-03 | 3 | `flutter test test/presentation/common/empty_state_test.dart test/presentation/common/haptic_mixin_test.dart test/presentation/screens/shell/app_shell_test.dart` | ✅ Test command |

All tasks have `<automated>` commands. Test creation tasks (01-01 Task 0, 01-02 Task 5, 01-03 Task 4) use `flutter test` behavioral commands. Implementation tasks use `flutter analyze` static analysis.

### Check 8b — Feedback Latency

All automated commands are fast (`flutter analyze` < 10s, `flutter test` < 30s for unit tests). No watch mode flags. No E2E suites. **PASS**

### Check 8c — Sampling Continuity

Wave 1: 4 tasks, 1 with `flutter test` (Task 0) → 1/4 verified behaviorally, 4/4 have automated verify ✅
Wave 2: 5 tasks, 1 with `flutter test` (Task 5) → 1/5 verified behaviorally, 5/5 have automated verify ✅
Wave 3: 4 tasks, 1 with `flutter test` (Task 4) → 1/4 verified behaviorally, 4/4 have automated verify ✅

No consecutive windows of 3+ implementation tasks without verification. **PASS**

### Check 8d — Wave 0 Completeness

No `<automated>MISSING</automated>` references in plans. All test files are created by named tasks before their verify commands run. **PASS**

**Overall Dimension 8: PASS** — VALIDATION.md exists, all tasks have automated verify, test commands are fast, sampling continuity maintained, no Wave 0 gaps.

---

## Dimension 9: Cross-Plan Data Contracts

| Shared Entity | Plan A (producer) | Plan B (consumer) | Compatible? |
|---------------|-------------------|-------------------|-------------|
| User entity | Plan 02 Task 1 (domain/entities/user.dart) | Plan 03 Task 2 (uses User.hasCompletedOnboarding) | ✅ Interface defined before consumed |
| Auth providers | Plan 02 Task 4 (auth_providers.dart) | Plan 03 Task 2 (sign_in_screen reads authNotifierProvider) | ✅ Provider defined before consumed |
| Theme tokens | Plan 01 Task 2 (app_theme.dart, app_colors.dart) | Plan 02 Task 4, Plan 03 Task 1/2/3 (all reference AppColors/AppTextStyles) | ✅ Theme defined before consumed |
| Validators | Plan 01 Task 3 (validators.dart) | Plan 03 Task 2 (onboarding_screen uses validatePhone/validateName) | ✅ Validators defined before consumed |
| NhostClient | Plan 01 Task 2 (main.dart creates + overrides) | Plan 02 Task 4 (nhostClientProvider throw UnimplementedError, overridden in main) | ✅ Consistent — both expect overrideWithValue |
| FCM token | Plan 02 Task 3 (notification_service stores in profiles) | No downstream consumer in Phase 1 | ✅ No conflict |

**Result: PASS** — All shared data contracts are compatible. No conflicting transforms. Producer plans execute before consumer plans.

---

## Dimension 10: AGENTS.md Compliance

AGENTS.md directives checked:

| Directive | Plan Compliance | Status |
|-----------|----------------|--------|
| Clean architecture: `lib/core/ \| data/ \| domain/ \| presentation/ \| services/ \| di/` | All 3 plans follow this structure exactly | ✅ |
| Riverpod DI | flutter_riverpod in pubspec, providers in di/ | ✅ |
| Dark-only theme | AppTheme.dark single theme, no light mode | ✅ |
| FCFA as integers | formatFCFA(int amount) in Plan 01 Task 3 | ✅ |
| French default | All strings in French (app_strings.dart, UI text) | ✅ |
| Match migration table names | Plan 02 references profiles table columns exactly | ✅ |
| UUIDs use gen_random_uuid() | Not applicable at Flutter layer | N/A |
| Read PRD.md section 2.5 for structure | Referenced in Plan 01 Task 2 | ✅ |
| Use theme.dart tokens directly | Plan 01 Task 2 copies from theme.dart | ✅ |

**Result: PASS** — All AGENTS.md directives respected.

---

## Dimension 11: Research Resolution

RESEARCH.md `## Open Questions (RESOLVED)` section (line 742):

```markdown
## Open Questions (RESOLVED)

1. **How to detect new vs returning users?** — **(RESOLVED by Plan 02 Task 1: `User.hasCompletedOnboarding`)**
   - Decision: Check if `phone != null && firstName != null && lastName != null`...

2. **Where to store Nhost subdomain/region and Google client IDs?** — **(RESOLVED by Plan 01 Task 2: `--dart-define`)**
   - Decision: Use `String.fromEnvironment('NHOST_SUBDOMAIN')`...

3. **Should FCM permission be requested immediately after sign-in or deferred?** — **(RESOLVED by Plan 02 Task 4: called in `authNotifierProvider.signInWithGoogle()`)**
   - Decision: `NotificationService.initialize()` is called inside `AuthNotifier.signInWithGoogle()`...
```

- Section heading has `(RESOLVED)` suffix ✅
- All 3 questions have inline `RESOLVED` markers ✅
- Each resolution references the specific plan task that implements it ✅

**Result: PASS**

---

## Dimension 12: Pattern Compliance

No `PATTERNS.md` file exists for this phase.

**Result: SKIPPED** (no PATTERNS.md found)

---

## Warnings (should fix)

**1. [scope_sanity] Plan 01-02 has 5 tasks with 24 files**
- Plan: 01-02
- Metrics: tasks: 5, files: 24
- Assessment: Exceeds the 2-3 task target. However, Task 5 (test skeleton creation) is lightweight — creates 3 test files with behavioral tests but no complex implementation logic. The 4 substantive tasks cover distinct architectural layers (domain, data, services, DI/routing). Acceptable for execution but monitor Task 2 (data layer, 7 files) for complexity creep.

**2. [scope_sanity] Plan 01-03 has 4 tasks with 15 files**
- Plan: 01-03
- Metrics: tasks: 4, files: 15
- Assessment: At the upper limit. Task 4 (test skeletons) is lightweight. The 3 substantive tasks cover widgets, auth screens, and shell screens. Acceptable but close to the boundary.

**3. [scope_sanity] Plan 01-01 has 4 tasks with 13 files**
- Plan: 01-01
- Metrics: tasks: 4, files: 13
- Assessment: Acceptable for greenfield scaffolding. Task 0 (test skeleton) is lightweight. The 3 substantive tasks cover project creation, theme integration, and core utilities.

---

## Structured Issues

```yaml
issues:
  - plan: "01-02"
    dimension: scope_sanity
    severity: warning
    description: "Plan 01-02 has 5 tasks with 24 files — exceeds 2-3 task target. Task 5 (test skeletons) is lightweight; 4 substantive tasks cover distinct layers."
    metrics:
      tasks: 5
      files: 24
    fix_hint: "Acceptable for execution — monitor Task 2 (data layer, 7 files) for complexity creep during implementation"

  - plan: "01-03"
    dimension: scope_sanity
    severity: warning
    description: "Plan 01-03 has 4 tasks with 15 files — at upper limit. Task 4 (test skeletons) is lightweight."
    metrics:
      tasks: 4
      files: 15
    fix_hint: "Acceptable — 3 substantive tasks cover widgets, auth screens, and shell screens"

  - plan: "01-01"
    dimension: scope_sanity
    severity: warning
    description: "Plan 01-01 has 4 tasks with 13 files — acceptable for greenfield scaffolding."
    metrics:
      tasks: 4
      files: 13
    fix_hint: "Acceptable for initial project setup — Task 0 (test) is lightweight"
```

---

## Recommendation

**VERIFICATION PASSED.** All 6 previous issues have been resolved. The 3 remaining warnings are scope-related and were already accepted in the previous review — they reflect the reality that Phase 1 is a greenfield setup phase with inherently higher file counts and test skeleton tasks that are lightweight.

Plans are ready for execution. Run `/gsd-execute-phase 1` to proceed.
