# Phase 1: Project Setup + Auth + Shell - Context

**Gathered:** 2026-05-19
**Status:** Ready for planning

<domain>
## Phase Boundary

Flutter project initialization with Google OAuth sign-in (Nhost Auth), onboarding flow for new users, and app shell with 4-tab bottom navigation. Dark-only theme with Inter font and kelly green (#00C805) accent. FCM token captured and stored on login.

**Delivers:** User taps "Continue with Google" → signs in → sees onboarding (new) or home screen (returning) → bottom nav with Home, Activity, Messages, Profile tabs.

</domain>

<decisions>
## Implementation Decisions

### FCM Token Strategy
- **D-01:** FCM token stored in Nhost `profiles` table only — no local caching needed (NOTF-08)
- **D-02:** Use `firebase_messaging` package directly (not Nhost SDK wrapper)
- **D-03:** Token captured after successful Google auth, before onboarding flow
- **D-04:** Token updated on each login to handle device changes

### Stack Decisions (from PROJECT.md / AGENTS.md — locked)
- **D-05:** State management: Riverpod (specified in AGENTS.md)
- **D-06:** Architecture: Clean architecture — `lib/core/ | data/ | domain/ | presentation/ | services/ | di/`
- **D-07:** Auth: Nhost Auth with Google OAuth provider
- **D-08:** Local cache: Isar (for future offline mode — initialized in Phase 1)
- **D-09:** HTTP/GraphQL: Nhost Flutter SDK for Hasura GraphQL access

### UI Decisions (from DESIGN.md / theme.dart — locked)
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

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Product & Requirements
- `PRD.md` — Full product spec: architecture, API operations, state machines, ADRs, permissions
- `.planning/REQUIREMENTS.md` — v1 requirements with phase traceability (AUTH-01 through UI-13 for this phase)
- `.planning/ROADMAP.md` — Phase 1 goal, success criteria, and dependencies

### Design System
- `DESIGN.md` — Complete design system: colors, typography, spacing, components, screen wireframes
- `theme.dart` — Flutter design tokens: `AppColors`, `AppTextStyles`, `AppSpacing`, `AppRadius`, `AppShadows`, `AppMotion`, `AppTheme`

### Database Schema
- `migrations/001_core_schema.sql` — Postgres schema with triggers, functions, Hasura permissions
- `migrations/002_seed_data.sql` — Seed data: 13 categories, skills, 20 Dakar zones, app settings

### Project Context
- `.planning/PROJECT.md` — Project overview, key decisions, constraints, risks
- `.planning/STATE.md` — Current workflow state and phase progress

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `theme.dart`: Complete Flutter `ThemeData` with all widget themes pre-configured (buttons, inputs, cards, bottom nav, dialogs, chips, bottom sheets, switches, tabs, snackbars, FAB, progress indicators, dividers, list tiles, icons). Drop-in ready — no additional theme configuration needed.
- `migrations/001_core_schema.sql`: `profiles` table with `fcm_token` column already defined — FCM token storage is schema-ready.
- `migrations/002_seed_data.sql`: Categories and zones seed data — static data for offline caching (OFF-05) is pre-populated.

### Established Patterns
- Design tokens follow Robinhood-inspired dark theme pattern — all colors, typography, spacing, radius, shadows, and motion are defined in standalone classes (`AppColors`, `AppTextStyles`, etc.) before being composed into `AppTheme`.
- SQL migrations use numbered prefix convention (`001_`, `002_`) — follow this for any future migrations.
- FCFA amounts stored as integers in Postgres — never FLOAT or DECIMAL.

### Integration Points
- Nhost Auth: Google OAuth provider configured in Nhost dashboard — Flutter app uses `nhost` package for sign-in.
- Hasura GraphQL: Auto-generated operations from Postgres schema — Flutter app queries/mutations via Nhost GraphQL client.
- FCM: `firebase_messaging` package integrates with Nhost profiles table via `update_profiles` mutation.
- Isar: Local database for offline cache — initialize in Phase 1, populate in later phases.

</code_context>

<specifics>
## Specific Ideas

- App launch target: < 2 seconds (success criterion #5 from ROADMAP.md)
- Onboarding should be minimal: phone, name, role selection — then straight to home screen
- Returning users skip onboarding entirely — session persists via JWT refresh (AUTH-04)
- Empty states needed on all 4 tabs initially (Home, Activity, Messages, Profile have no data for new users)

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope.

</deferred>

---

*Phase: 1-Project Setup + Auth + Shell*
*Context gathered: 2026-05-19*
