# Phase 04: Open Requests + Direct Bookings - Context

**Gathered:** 2026-05-22
**Status:** Ready for planning

<domain>
## Phase Boundary

Customer can post open requests (category + description + zone + urgency + optional photos) for artisans to apply to, or book artisans directly (date/time + description). Artisans receive notifications and can accept/reject bookings. Includes booking state machine (pending → accepted → in_progress → completed), auto-expiry (24h for pending bookings, 48h for open requests), cancellation with reason, and no-show reporting.

**Delivers:** 6 screens — Open Request Creation, Open Request Detail (customer view with applications), Booking Creation (direct booking), Booking Detail (status + actions), Booking List (Activity tab with filters), Artisan Dashboard (incoming requests + schedule).

</domain>

<decisions>
## Implementation Decisions

### Open Request + Booking Photos
- **D-01:** Both open requests AND direct bookings allow up to 3 optional photos each
- **D-02:** Photo compression: 800px max dimension, JPEG quality 80%, target ~200-400KB per photo — same as Phase 2 KYC compression
- **D-03:** Reuse Phase 2 camera/gallery picker pattern (both capture and upload available)
- **D-04:** Photos stored in Nhost Storage with `uploads` table purpose = `request_photo` or `booking_photo`

### Artisan Dashboard — Request Discovery
- **D-05:** Artisans see open requests for ALL zones they registered in (up to 3), not just current GPS zone
- **D-06:** Uses existing `artisan_profile_zones` junction table for zone matching
- **D-07:** Real-time GraphQL subscription on `requests` table when app is open/foreground — new requests appear instantly with badge/animation
- **D-08:** FCM push notification (NOTF-01) when app is closed/background — tapping opens artisan dashboard
- **D-09:** Hybrid approach: subscription for open app, push for closed app

### Booking Cancellation Flow
- **D-10:** Cancellation reasons (predefined list): `Urgence personnelle`, `Artisan en retard`, `Problème résolu`, `Changement de plans`, `Autre`
- **D-11:** Cancellation UI: bottom sheet modal with reason selector + "Confirmer l'annulation" button
- **D-12:** Cancellation is immediate on confirm — no pending state, no approval from other party
- **D-13:** Either party can cancel an `accepted` booking (customer or artisan)

### No-Show Handling
- **D-14:** Push notification sent to customer at scheduled time + 30min grace period with direct "Signaler no-show" action
- **D-15:** Booking detail screen also shows "Signaler un no-show" button after T+30min (fallback if notification missed)
- **D-16:** No-show sets booking status to `no_show` — no dispute flow in MVP (deferred to Phase 7)

### Booking List (Activity Tab) — Customer View
- **D-17:** Filter tabs: Toutes / À venir / En cours / Terminées / Annulées
- **D-18:** "À venir" = pending + accepted with future date; "En cours" = in_progress
- **D-19:** No swipe actions on customer booking list — tap-based actions only

### Swipe Actions — Artisan Dashboard
- **D-20:** Swipe actions ONLY on artisan dashboard incoming bookings list
- **D-21:** Swipe right = "Accepter" (green background), swipe left = "Refuser" (red background)
- **D-22:** Swipe actions for `pending` bookings only — not for already-accepted or completed bookings

### Agent's Discretion
- GraphQL subscription deduplication strategy for artisan dashboard — researcher to determine best practice
- Bottom sheet modal animation and exact layout — planner to design based on existing `BottomSheet` patterns
- No-show push notification scheduling mechanism (local notification vs FCM scheduled push) — researcher to determine simplest reliable approach for MVP
- Booking card exact layout within Activity tab list — match Stitch screen compact format
- Exact timestamp formatting for booking list ("Aujourd'hui", "Demain", or full date) — use existing date formatting utility

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Product & Requirements
- `PRD.md` — Full product spec: architecture, API operations, state machines, ADRs, permissions
- `.planning/REQUIREMENTS.md` — v1 requirements (REQ-01 through REQ-06, BK-01 through BK-07, NOTF-01, NOTF-02, UI-06, UI-10)
- `.planning/ROADMAP.md` — Phase 4 goal, success criteria, and dependencies

### Design System
- `DESIGN.md` — Complete design system: colors, typography, spacing, components, screen wireframes
- `theme.dart` — Flutter design tokens: `AppColors`, `AppTextStyles`, `AppSpacing`, `AppRadius`, `AppShadows`, `AppMotion`, `AppTheme`

### Database Schema
- `migrations/001_core_schema.sql` — Postgres schema: `requests`, `bookings`, `profiles`, `artisan_profiles`, `zones`, `categories`, `uploads` tables
- `migrations/002_seed_data.sql` — Seed data: 13 categories, 20 Dakar zones

### Stitch Screens
- `.planning/phases/04-open-requests-bookings/STITCH-SCREENS.md` — 6 screen prompts: Open Request Creation, Open Request Detail, Booking Creation, Booking Detail, Booking List, Artisan Dashboard

### Project Context
- `.planning/PROJECT.md` — Project overview, key decisions, constraints, risks
- `.planning/STATE.md` — Current workflow state and phase progress
- `.planning/phases/01-project-setup-auth-shell/01-CONTEXT.md` — Phase 1 decisions (reusable widgets, patterns, FCM, auth)
- `.planning/phases/02-artisan-profile-kyc/02-CONTEXT.md` — Phase 2 decisions (KYC photo upload, compression, profile patterns)
- `.planning/phases/03-search-discovery/03-CONTEXT.md` — Phase 3 decisions (zone detection, search patterns, artisan cards)

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `PrimaryButton` (3 variants: primary/secondary/danger) — use for "Publier la demande", "Confirmer la réservation", "Accepter", "Annuler" buttons
- `InputField` — styled text input with dark theme — reuse for description textarea, address field
- `EmptyState` — empty state widget for booking lists with no data
- `HapticFeedbackHelper` — haptic feedback on booking accept/reject, cancellation confirm
- `AppColors`, `AppDimensions`, `AppStrings` — centralized constants for colors, spacing, localization strings
- `theme.dart` — complete `ThemeData` with chip, card, bottom nav, button themes pre-configured
- Phase 2 photo picker + compression flow — reuse for request/booking photo attachment

### Established Patterns
- Clean architecture: `lib/core/ | data/ | domain/ | presentation/ | services/ | di/`
- Riverpod for state management — `di/` directory with provider organization
- Nhost SDK for GraphQL access — `data/datasources/` and `data/repositories/`
- FCFA stored as integers — displacement fee display uses integer formatting
- French default language — all UI text in French via `AppStrings`
- Dark-only theme — `AppTheme.dark` is the single theme
- Bottom sheet modals — established pattern from Phase 2/3 for forms and selectors

### Integration Points
- Hasura GraphQL: `insert_requests`, `insert_bookings`, `update_bookings`, `subscription requests`, `subscription bookings`
- Hasura Event Triggers → Nhost serverless functions → FCM: new request notifications (NOTF-01), booking status changes (NOTF-02)
- Nhost Storage: request/booking photos uploaded to S3-compatible storage
- PostGIS: Zone matching for artisan dashboard via `artisan_profile_zones`
- Isar: Cache bookings list for offline viewing (Phase 6 will expand offline)

</code_context>

<specifics>
## Specific Ideas

- Open request creation screen: category dropdown with icon, description textarea with 500 char counter, urgency chips (Normal / Urgent [orange] / Très urgent [red]), zone selector (auto-detected with manual fallback), optional date/time picker, photo attachment (camera icon), green "Publier la demande" pill + gray "Annuler"
- Open request detail (customer): request card with category, description, urgency pill, zone, posted time, photo thumbnails. "Candidatures (N)" section with applicant cards (48px photo, name, rating, verified badge, experience, accept/refuse buttons). Accepted applicant highlighted with green border.
- Booking creation: artisan summary card at top (48px photo, name, rating, category • zone, displacement fee). Date picker (calendar), time picker, description textarea (300 char), address field. Summary box with recap. Green "Confirmer la réservation" pill. Info text: "L'artisan aura 24h pour accepter votre demande."
- Booking detail: status pill at top (En attente [orange], Accepté [green], En cours [blue], Terminé [gray], Annulé [red]). Booking card with date/time, artisan info, description, address, cost. Action buttons vary by state. Timeline section with timestamped events.
- Booking list (Activity tab): filter tabs (Toutes / À venir / En cours / Terminées / Annulées), booking cards with date/time header, status pill, artisan name + photo, description, address, action button. Pull-to-refresh. Empty state with illustration + "Trouver un artisan" CTA.
- Artisan dashboard: online toggle (EN LIGNE / HORS LIGNE), notification bell, "Demandes entrantes" section with request cards (category, zone, urgency, time, description preview, accept/refuse buttons), "Aujourd'hui" timeline of confirmed bookings, "Cette semaine" summary.
- All UI text in French — use `AppStrings` for localization
- Booking state transitions show haptic feedback (UI-11)

</specifics>

<deferred>
## Deferred Ideas

- **Dispute/no-show dispute flow** — Customer disputing a no-show or artisan disputing a false no-show report. Requires Phase 7 dispute infrastructure.
- **Booking reminder notification (2h before)** — PRD mentions this as a notification type. Deferred to Phase 5/6 when notification system is more mature.
- **Rebooking / repeat booking** — Quick rebook with same artisan. New capability, could be its own micro-phase.
- **Real-time artisan location tracking during booking** — PRD "GPS temps réel" is V2 / out of scope.

</deferred>

---

*Phase: 04-Open Requests + Direct Bookings*
*Context gathered: 2026-05-22*
