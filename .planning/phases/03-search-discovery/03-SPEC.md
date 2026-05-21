# Phase 3: Search & Discovery — Specification

**Created:** 2026-05-21
**Ambiguity score:** 0.14
**Requirements:** 8 locked

## Goal

Customer can search, filter, and browse artisans by category, zone (5km GPS radius or manual commune selection), rating, and fee. Results sorted by relevance score. Three screens delivered: Home (category grid + search + popular artisans), Search Results (filtered list with filter chips), Artisan Detail (full profile with bio, stats, services, reviews, booking CTA).

## Background

Phases 1 and 2 are complete. The database has `artisan_profiles`, `categories`, `skills`, `zones`, `artisan_profile_categories`, `artisan_profile_skills`, `artisan_profile_zones`, and `reviews` tables. The schema includes a `search_vector` tsvector column, a computed `artisan_search_score()` function, and PostGIS coordinates on zones. Seed data includes 13 categories, ~40 skills, and 20 Dakar communes.

The Flutter app has: auth flow, onboarding, 4-tab shell, artisan profile edit, KYC submission, KYC status screen, reusable widgets (`PrimaryButton`, `InputField`, `EmptyState`, `HapticFeedbackHelper`), and design tokens (`theme.dart`).

What does NOT exist yet: home screen content (currently shows placeholder), search functionality, category grid, zone detection, artisan cards, search results screen, artisan detail screen, GraphQL queries for artisan search, Isar caching for static data.

## Requirements

1. **Category-based search**: Customer can search artisans by selecting a category or typing in the search bar.
   - Current: Home screen shows placeholder; no search functionality exists
   - Target: Search bar on home screen accepts text input; tapping a category navigates to filtered search results. Full-text search matches artisan bio, skills, category names, and zone names via Postgres tsvector.
   - Acceptance: Typing "plombier" returns artisans whose bio, skills, or category match; tapping "Plombier" category chip shows same filtered results

2. **GPS zone detection with radius search**: Customer's zone is auto-detected via GPS with 5km radius search; manual dropdown of 20 Dakar communes as fallback.
   - Current: No GPS permission request or zone detection exists
   - Target: On first zone-dependent action, app requests GPS permission. If granted, uses PostGIS to find artisans within 5km of user's position. If denied/unavailable, shows dropdown of 20 seeded Dakar communes. Zone selector visible on home screen showing current zone.
   - Acceptance: With GPS enabled, search results include artisans within 5km; with GPS disabled, dropdown shows 20 communes; selecting a commune filters results to artisans serving that zone

3. **Rating filter**: Customer can filter results by minimum rating via a bottom sheet modal.
   - Current: No filter mechanism exists
   - Target: "Note ⭐ 4.0+" chip opens a bottom sheet where user selects minimum rating (e.g., 3.0+, 4.0+, 4.5+). Applied filter updates results.
   - Acceptance: Selecting "4.0+" in the bottom sheet returns only artisans with average_rating >= 4.0; chip shows active state (primary-20 background)

4. **Fee filter**: Customer can filter results by maximum displacement fee via a bottom sheet modal.
   - Current: No filter mechanism exists
   - Target: "Prix 💰" chip opens a bottom sheet with a slider or input for max fee in FCFA. Applied filter updates results.
   - Acceptance: Setting max fee to 5000 FCFA returns only artisans with min_displacement_fee <= 5000; chip shows active state

5. **Verified filter**: Customer can filter results to show only verified artisans.
   - Current: No filter mechanism exists
   - Target: "Vérifié 🔵" chip toggles `is_verified = true` filter. Applied filter updates results.
   - Acceptance: Tapping chip returns only artisans where is_verified = true; chip shows active state

6. **Relevance-sorted results**: Results sorted by relevance score: `(avg_rating × 0.5) + (is_verified × 0.3) + (is_verified_plus × 0.2)`.
   - Current: No search results or sorting exists
   - Target: All search and filter queries use the `artisan_search_score()` computed field for ordering, descending.
   - Acceptance: For a fixed set of filters, results are ordered with highest-scoring artisans first; verified artisans with higher ratings appear above unverified ones

7. **Paginated results with explicit load-more**: Results paginated at 20 per page with "Charger plus" button.
   - Current: No pagination exists
   - Target: Search results load 20 items initially. "Charger plus" button at bottom fetches next 20. Button disappears when no more results.
   - Acceptance: Initial load returns exactly 20 (or fewer if total < 20); tapping "Charger plus" appends next 20; button hidden when all results loaded

8. **Artisan detail with full profile**: Artisan detail screen shows photo, name, verified badge, rating, stats (experience, bookings, acceptance rate), bio, services with FCFA prices, zone list, recent reviews, and sticky "Réserver" button.
   - Current: No artisan detail screen exists
   - Target: Tapping an artisan card navigates to detail screen with all sections. Acceptance rate calculated from bookings (shows 0% if no bookings). "Contacter" button hidden entirely (Phase 5). "Réserver" navigates to Phase 4 booking form.
   - Acceptance: Detail screen renders all sections for an artisan with complete profile; acceptance rate shows 0% for artisan with no bookings; "Réserver" navigates to booking route; "Contacter" is not visible

## Boundaries

**In scope:**
- Home screen: zone selector, search bar, 3×4 category grid with emoji icons, "Populaires près de vous" section (3 verified artisans sorted by relevance score within 5km)
- Search results screen: 3 filter chips (Note, Prix, Vérifié) with bottom sheet modals, paginated artisan card list (20/page), pull-to-refresh, "Charger plus" button
- Artisan detail screen: full profile display with photo, name, badge, rating, stats row, bio, services with FCFA prices, zone list, recent reviews, sticky bottom bar with "Réserver"
- GraphQL queries: artisan search with category/zone/rating/fee filters, relevance sorting, pagination
- Isar caching: zones and categories cached as static data (OFF-05), search results cached with 1h TTL (OFF-04)
- GPS zone detection: 5km PostGIS radius search, manual commune dropdown fallback
- Empty states: no-results (with zone expansion hint), no-popular-artisans, network error (with retry)

**Out of scope:**
- Booking creation — Phase 4 delivers the booking form and state machine
- Chat/messaging — Phase 5; "Contacter" button hidden entirely on detail screen
- Voice calls — Phase 5
- Reviews creation — Phase 6; this phase only displays existing reviews on artisan detail
- Offline action queuing — Phase 6
- Saving/favoriting artisans — no bookmark or wishlist feature; separate backlog item
- Sharing artisan profiles — no share-to-social or link generation; separate backlog item
- "Disponible" filter — removed from chip row; no availability data exists in schema
- Push notifications — Phase 4+
- Dispute/blocking — Phase 7

## Constraints

- Relevance formula is locked: `(avg_rating × 0.5) + (is_verified × 0.3) + (is_verified_plus × 0.2)` — must use `artisan_search_score()` computed field
- GPS radius: 5km fixed for MVP — not user-configurable
- Pagination: 20 results per page, cursor-based (not offset) — the database will grow and offset pagination degrades
- Cache TTL: 1 hour for search results — stale data shown with "Mis à jour il y a X min" caption, not loading skeleton
- Filter chips: exactly 3 (Note, Prix, Vérifié) — "Disponible" excluded
- Filter interaction: bottom sheet modal for Note and Prix; toggle for Vérifié
- FCFA amounts displayed as integers — no decimals
- All UI text in French via `AppStrings`
- Dark-only theme — no light mode
- Artisan detail acceptance rate: calculated from bookings table; shows 0% when no bookings exist

## Acceptance Criteria

- [ ] Home screen renders: zone selector, search bar, 13-category grid (3×4 + 1), "Populaires près de vous" with up to 3 artisan cards
- [ ] Search bar text input triggers full-text search matching bio, skills, category names, and zone names
- [ ] Tapping a category navigates to search results filtered by that category + user's zone
- [ ] GPS permission requested on first zone-dependent action; 5km PostGIS radius search returns correct artisans
- [ ] GPS fallback shows dropdown of 20 Dakar communes; selecting one filters results
- [ ] "Note ⭐" chip opens bottom sheet; selecting minimum rating filters results correctly
- [ ] "Prix 💰" chip opens bottom sheet; setting max fee filters results correctly
- [ ] "Vérifié 🔵" chip toggles verified-only filter; active state uses primary-20 background
- [ ] Results sorted by relevance score descending (verified + high rating first)
- [ ] Search results paginated at 20 per page with "Charger plus" button
- [ ] "Charger plus" button hidden when all results loaded
- [ ] Pull-to-refresh on search results triggers refetch with green spinner
- [ ] Artisan detail screen shows: photo, name, verified badge, rating, stats (experience, bookings, acceptance rate), bio, services, zones, reviews
- [ ] Acceptance rate shows 0% for artisan with no bookings
- [ ] "Réserver" button navigates to booking route; "Contacter" is not visible
- [ ] Empty state shown when 0 results with zone expansion hint
- [ ] Error state shown on network failure with retry button
- [ ] Zones and categories cached in Isar as static data
- [ ] Search results cached in Isar with 1h TTL; stale indicator shows "Mis à jour il y a X min"

## Ambiguity Report

| Dimension          | Score | Min  | Status | Notes                              |
|--------------------|-------|------|--------|------------------------------------|
| Goal Clarity       | 0.92  | 0.75 | ✓      | Specific outcome with 3 screens    |
| Boundary Clarity   | 0.85  | 0.70 | ✓      | Explicit in/out scope lists        |
| Constraint Clarity | 0.85  | 0.65 | ✓      | Formula, radius, pagination locked |
| Acceptance Criteria| 0.80  | 0.70 | ✓      | 18 pass/fail criteria              |
| **Ambiguity**      | 0.14  | ≤0.20| ✓      |                                    |

Status: ✓ = met minimum, ⚠ = below minimum (planner treats as assumption)

## Interview Log

| Round | Perspective     | Question summary                          | Decision locked                              |
|-------|-----------------|-------------------------------------------|----------------------------------------------|
| 1     | Researcher      | Zone matching strategy?                   | 5km PostGIS radius search                    |
| 1     | Researcher      | Full-text search scope?                   | Bio + skills + category names + zone names   |
| 2     | Simplifier      | "Populaires" ranking algorithm?           | Same relevance score as search results       |
| 2     | Simplifier      | Artisan detail minimum scope?             | All sections ship — nothing cut              |
| 2     | Simplifier      | Acceptance rate before bookings?          | Calculate from bookings, show 0% initially   |
| 3     | Boundary Keeper | Explicit out-of-scope items?              | Favoriting, sharing artisan profiles         |
| 3     | Boundary Keeper | Filter chip interaction?                  | Bottom sheet modal for Note/Prix, toggle for Vérifié |
| 3     | Boundary Keeper | "Disponible" filter meaning?              | Remove — no availability data exists         |
| 4     | Failure Analyst | 0 results empty state?                    | Empty state with zone expansion hint         |
| 4     | Failure Analyst | Network error behavior?                   | Error state with retry button                |

---

*Phase: 03-search-discovery*
*Spec created: 2026-05-21*
*Next step: /gsd-discuss-phase 3 — implementation decisions (GraphQL query structure, Riverpod provider design, widget composition, etc.)*
