# Phase 03: Search & Discovery - Context

**Gathered:** 2026-05-20
**Status:** Ready for planning

<domain>
## Phase Boundary

Customer can search and filter artisans by category, zone, rating, and fee. Home screen shows category grid + search bar + "Populaires près de vous" section. GPS auto-detects user's zone with manual dropdown of 20 Dakar communes as fallback. Search results sorted by relevance score. Pull-to-refresh supported. Zones and categories cached offline as static data (OFF-05).

**Delivers:** 3 screens — Home (category grid + search + popular artisans), Search Results (filtered list with filter chips), Artisan Detail (full profile with bio, services, reviews, booking CTA).

</domain>

<decisions>
## Implementation Decisions

### Home Screen — 'Populaires' Section
- **D-01:** Show verified artisans only, filtered by proximity to user's GPS zone, sorted by rating
- **D-02:** Display exactly 3 artisans in the "Populaires près de vous" section (matches Stitch screen spec)
- **D-03:** Each card shows: photo, name, rating, verified badge, category, zone, displacement fee, green "Réserver" button

### Zone Detection Strategy
- **D-04:** Request GPS permission on first zone-dependent action (not during onboarding) — less intrusive
- **D-05:** Do NOT persist last-selected zone between sessions — always use current GPS position
- **D-06:** If GPS unavailable, show dropdown of 20 Dakar communes for manual selection
- **D-07:** Zone selector visible on home screen (current zone displayed, tappable to change)

### Search Results Pagination & Caching
- **D-08:** Explicit "Charger plus" button for pagination (not infinite scroll) — 20 results per page (SRCH-07)
- **D-09:** Show cached results immediately with "last updated X min ago" indicator — pull-to-refresh updates
- **D-10:** Cache TTL: 1 hour (OFF-04) — stale data shown with refresh indicator, not loading skeleton

### Artisan Detail → Booking Flow
- **D-11:** "Contacter" button hidden entirely on artisan detail (gated feature, Phase 5) — no disabled state or tooltip
- **D-12:** "Réserver" button navigates directly to Phase 4 booking form — no intermediate confirmation step

### Relevance Score (locked by SRCH-05)
- **D-13:** Relevance formula: `(avg_rating × 0.5) + (is_verified × 0.3) + (is_verified_plus × 0.2)`

### Agent's Discretion
- Filter chip visual design (active/inactive states, icon usage) — planner to design based on DESIGN.md chip patterns
- Category grid icon selection (emoji vs custom icons) — use Stitch screen as reference
- Artisan card layout details within the list — match Stitch screen compact format
- GraphQL query structure for search (single query with filters vs separate queries) — researcher to determine optimal approach
- Empty state illustrations for no-results scenarios — use existing `EmptyState` widget pattern

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Product & Requirements
- `PRD.md` — Full product spec: architecture, API operations, state machines, ADRs, permissions
- `.planning/REQUIREMENTS.md` — v1 requirements (SRCH-01 through SRCH-07, OFF-05, UI-05, UI-09)
- `.planning/ROADMAP.md` — Phase 3 goal, success criteria, and dependencies

### Design System
- `DESIGN.md` — Complete design system: colors, typography, spacing, components, screen wireframes
- `theme.dart` — Flutter design tokens: `AppColors`, `AppTextStyles`, `AppSpacing`, `AppRadius`, `AppShadows`, `AppMotion`, `AppTheme`

### Database Schema
- `migrations/001_core_schema.sql` — Postgres schema: `artisan_profiles`, `categories`, `zones`, `artisan_categories`, `artisan_zones`, `reviews` tables
- `migrations/002_seed_data.sql` — Seed data: 13 categories, skills, 20 Dakar zones

### Stitch Screens
- `.planning/phases/03-search-discovery/STITCH-SCREENS.md` — 3 screen prompts: Home, Search Results, Artisan Detail

### Project Context
- `.planning/PROJECT.md` — Project overview, key decisions, constraints, risks
- `.planning/STATE.md` — Current workflow state and phase progress
- `.planning/phases/01-project-setup-auth-shell/01-CONTEXT.md` — Phase 1 decisions (reusable widgets, patterns)
- `.planning/phases/02-artisan-profile-kyc/02-CONTEXT.md` — Phase 2 decisions (category/zone selection UX, reusable components)

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `PrimaryButton` (3 variants: primary/secondary/danger) — use for "Réserver" buttons, filter actions
- `InputField` — styled text input with dark theme — reuse for search bar
- `EmptyState` — empty state widget for no-results scenarios
- `HapticFeedbackHelper` — haptic feedback on filter toggle, search, pull-to-refresh
- `AppColors`, `AppDimensions`, `AppStrings` — centralized constants for colors, spacing, localization strings
- `theme.dart` — complete `ThemeData` with chip, card, bottom nav, button themes pre-configured

### Established Patterns
- Clean architecture: `lib/core/ | data/ | domain/ | presentation/ | services/ | di/`
- Riverpod for state management — `di/` directory with provider organization
- Nhost SDK for GraphQL access — `data/datasources/` and `data/repositories/`
- FCFA stored as integers — displacement fee display uses integer formatting
- French default language — all UI text in French via `AppStrings`
- Dark-only theme — `AppTheme.dark` is the single theme

### Integration Points
- Hasura GraphQL: Search artisans via `artisan_profiles` query with category/zone/rating/fee filters
- PostGIS: Zone matching via GPS coordinates → commune lookup (SRCH-02)
- Postgres tsvector: Full-text search on artisan bio + skills (SRCH-06)
- Isar: Cache zones, categories, and search results (OFF-04, OFF-05)
- FCM: Push notifications not directly involved in this phase (Phase 4+)

</code_context>

<specifics>
## Specific Ideas

- Home screen must match Stitch screen: user avatar + greeting, search bar with placeholder "Plombier, électricien...", 3×4 category grid with emoji icons, "Populaires près de vous" section with 3 artisan cards
- Search results: filter chips row ("Note ⭐ 4.0+", "Prix 💰", "Vérifié 🔵", "Disponible 🟢"), result count caption, compact artisan cards
- Artisan detail: large circular photo (96px), name + verified badge, rating, stats row (experience, bookings, acceptance rate), bio, services with FCFA prices, zone list, recent reviews with artisan replies
- Sticky bottom bar on artisan detail: green "Réserver" pill + gray "Contacter" secondary (hidden per D-11)
- All UI text in French — use `AppStrings` for localization
- Pull-to-refresh on search results (UI-09)
- Artisan cards show: 48px circular photo, name + star rating, verified badge, category • zone, "Déplacement dès X FCFA", green "Réserver" button

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope.

</deferred>

---

*Phase: 03-Search & Discovery*
*Context gathered: 2026-05-20*
