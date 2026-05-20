# Phase 02: Artisan Profile + KYC + Admin Review - Context

**Gathered:** 2026-05-20
**Status:** Ready for planning

<domain>
## Phase Boundary

Customer activates artisan role by completing profile (bio, experience, categories, zones, displacement fee, payment methods) and submitting KYC documents (ID photo, professional card, selfie + optional diplomas). Admin reviews KYC via Forest Admin. Push notification sent on KYC result (approved/rejected).

**Delivers:** "Become an Artisan" CTA → profile form → KYC photo upload → pending status → admin review → verified/rejected notification → resubmission if rejected.

</domain>

<decisions>
## Implementation Decisions

### Profile Completeness Gating
- **D-01:** All artisan profile fields are required before KYC submission — no save-as-draft (simpler validation)
- **D-02:** Profile fields: photo, bio (200 chars), years of experience, categories (max 3), zones (max 3), displacement fee (FCFA integer), payment methods (Cash/Wave/Orange Money)

### KYC Photo Capture Flow
- **D-03:** Both camera capture and gallery upload available for KYC photos
- **D-04:** Client-side compression before upload: JPEG, max 800px, quality 80% (~200-400KB per photo)
- **D-05:** Compression critical due to 1GB Nhost storage limit

### KYC Submission Timing
- **D-06:** All 3 required photos uploaded in a single flow, then submit once (no step-by-step save-between)
- **D-07:** Optional diploma photos can be added in the same flow
- **D-08:** Simpler state management — no partial submission state to track

### Category/Zone Selection UX
- **D-09:** Categories: chip multi-select, max 3 categories (from 13 seeded categories)
- **D-10:** Zones: multi-select dropdown, max 3 zones (from 20 Dakar communes)
- **D-11:** No search/type-ahead needed — 13 categories and 20 zones are small enough for direct selection

### Limited Access Behavior
- **D-12:** Pre-KYC users (limited access) can browse artisans and create bookings as a customer
- **D-13:** Pre-KYC users cannot receive open requests or appear in search results
- **D-14:** Full artisan capabilities (receive requests, appear in search) only after KYC approved

### Agent's Discretion
- Form validation error messages and placement — planner to design based on existing `InputField` patterns
- KYC step indicator design (3 circles connected by lines vs other patterns) — use Stitch screen as reference
- Nhost Storage upload path structure for KYC documents — researcher to determine best practices

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Product & Requirements
- `PRD.md` — Full product spec: architecture, API operations, state machines, ADRs, permissions
- `.planning/REQUIREMENTS.md` — v1 requirements (AUTH-05, PROF-01–05, KYC-01–06, NOTF-04, ADMIN-01, ADMIN-02, ADMIN-05)
- `.planning/ROADMAP.md` — Phase 2 goal, success criteria, and dependencies

### Design System
- `DESIGN.md` — Complete design system: colors, typography, spacing, components, screen wireframes
- `theme.dart` — Flutter design tokens: `AppColors`, `AppTextStyles`, `AppSpacing`, `AppRadius`, `AppShadows`, `AppMotion`, `AppTheme`

### Database Schema
- `migrations/001_core_schema.sql` — Postgres schema: `profiles`, `artisan_profiles`, `kyc_documents`, `categories`, `zones`, `artisan_categories`, `artisan_zones` tables
- `migrations/002_seed_data.sql` — Seed data: 13 categories, skills, 20 Dakar zones

### Stitch Screens
- `.planning/phases/02-artisan-profile-kyc/STITCH-SCREENS.md` — 3 screen prompts: Profile Edit, KYC Submission, KYC Status

### Project Context
- `.planning/PROJECT.md` — Project overview, key decisions, constraints, risks
- `.planning/STATE.md` — Current workflow state and phase progress
- `.planning/phases/01-project-setup-auth-shell/01-CONTEXT.md` — Phase 1 decisions (reusable widgets, patterns)

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `PrimaryButton` (3 variants: primary/secondary/danger) — use for "Enregistrer", "Continuer", "Soumettre à nouveau" buttons
- `InputField` — styled text input with dark theme, validation, focus borders — reuse for all form fields
- `HapticFeedbackHelper` — haptic feedback on key interactions (already wired to PrimaryButton)
- `EmptyState` — empty state widget for list screens
- `AppColors`, `AppDimensions`, `AppStrings` — centralized constants for colors, spacing, localization strings

### Established Patterns
- Clean architecture: `lib/core/ | data/ | domain/ | presentation/ | services/ | di/`
- Riverpod for state management — `di/` directory with provider organization
- Nhost SDK for GraphQL access — `data/datasources/` and `data/repositories/`
- FCFA stored as integers — displacement fee field uses integer, not float
- French default language — all UI text in French

### Integration Points
- Nhost Storage: KYC photos uploaded to S3-compatible storage — need upload path convention (e.g., `kyc/{user_id}/{document_type}.jpg`)
- Hasura GraphQL: `insert_kyc_documents`, `update_artisan_profiles` mutations for profile/KYC submission
- FCM: Push notification for KYC result (NOTF-04) — Hasura event trigger → Nhost serverless function → FCM
- Forest Admin: Admin reviews KYC via direct Postgres connection — no Flutter code needed for admin side

</code_context>

<specifics>
## Specific Ideas

- Profile form should match Stitch screen: circular photo upload, bio textarea, experience stepper, category chips, zone dropdown, FCFA input, payment checkboxes
- KYC flow: 3-step indicator (ID → Card → Selfie) with dashed-border upload areas
- KYC status: centered layout with color-coded status (orange pending, green verified, red rejected)
- Rejected KYC shows rejection reason in red-bordered card with "Soumettre à nouveau" button
- All UI text in French — use `AppStrings` for localization
- Form validation: all fields required before proceeding to KYC step

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope.

</deferred>

---

*Phase: 02-Artisan Profile + KYC + Admin Review*
*Context gathered: 2026-05-20*
