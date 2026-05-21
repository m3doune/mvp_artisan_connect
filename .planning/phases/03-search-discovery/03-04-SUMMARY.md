---
phase: 03-search-discovery
plan: 04
subsystem: ui, search, api
tags: flutter, riverpod, graphql, artisan-detail, reviews, verified-badge

# Dependency graph
requires:
  - phase: 03-search-discovery
    plan: 02
    provides: GoRouter route for /artisan/:id, placeholder ArtisanDetailScreen
  - phase: 03-search-discovery
    plan: 03
    provides: RatingDisplay widget, search results navigation to /artisan/:id
provides:
  - ArtisanDetailScreen with full profile (photo, name, badge, rating, stats, bio, services, zones, reviews)
  - ArtisanDetail datasource using artisan_profiles_by_pk GraphQL query with reviews join
  - VerifiedBadge, ServiceListItem, ReviewCard, StickyBottomBar reusable widgets
  - Booking create placeholder route (/booking/create) for Phase 4
affects: [04]

# Tech tracking
tech-stack:
  added: []
  patterns:
    - ConsumerWidget + FutureBuilder for read-only detail fetching
    - ArtisanDetail entity combining profile + categories + zones + reviews

key-files:
  created:
    - artisanconnect/lib/domain/entities/artisan_detail.dart
    - artisanconnect/lib/domain/entities/review.dart
    - artisanconnect/lib/data/datasources/remote/graphql/artisan_detail_datasource.dart
    - artisanconnect/lib/domain/repositories/artisan_detail_repository.dart
    - artisanconnect/lib/data/repositories/artisan_detail_repository_impl.dart
    - artisanconnect/lib/di/artisan_detail_providers.dart
    - artisanconnect/lib/presentation/widgets/search/verified_badge.dart
    - artisanconnect/lib/presentation/widgets/search/service_list_item.dart
    - artisanconnect/lib/presentation/widgets/search/review_card.dart
    - artisanconnect/lib/presentation/widgets/search/sticky_bottom_bar.dart
    - artisanconnect/lib/presentation/screens/search/artisan_detail_screen.dart
    - artisanconnect/test/presentation/widgets/search/verified_badge_test.dart
    - artisanconnect/test/presentation/widgets/search/service_list_item_test.dart
    - artisanconnect/test/presentation/widgets/search/review_card_test.dart
    - artisanconnect/test/presentation/widgets/search/sticky_bottom_bar_test.dart
    - artisanconnect/test/presentation/screens/search/artisan_detail_screen_test.dart
  modified:
    - artisanconnect/lib/core/constants/app_strings.dart
    - artisanconnect/lib/di/nav_providers.dart

key-decisions:
  - "ArtisanDetailScreen uses ConsumerWidget + FutureBuilder over AsyncNotifier since the detail view is read-only with a single fetch"
  - "ServiceListItem does not duplicate 'FCFA' suffix (formatFCFA already includes it)"
  - "Stats row hardcodes 100% acceptance rate for MVP (actual rate requires completed bookings data)"
  - "TDD cycle used for all 4 detail widgets: 22 widget tests written before implementation"

patterns-established:
  - "Detail widgets: concise stateless components with DESIGN.md token matching"
  - "Sticky bottom bar via Positioned.bottom in Stack (not bottomNavigationBar) for flexible scrolling"

requirements-completed: [SRCH-05, UI-05, PROF-04]

# Metrics
duration: 5 min
completed: 2026-05-21
---

# Phase 3: Search & Discovery — Plan 04 Summary

**Artisan Detail screen with full profile display (photo, name, badge, rating, stats, bio, services in FCFA, zones, recent reviews with artisan replies), sticky bottom bar with "Réserver" button bridging to Phase 4 booking, plus GraphQL datasource for artisan_profiles_by_pk with reviews join.**

## Performance

- **Duration:** 5 min
- **Started:** 2026-05-21T18:33:26Z
- **Completed:** 2026-05-21T18:38:34Z
- **Tasks:** 3
- **Files modified:** 19 (17 created, 2 modified)

## Accomplishments

- ArtisanDetail entity combining profile data, categories (List\<String\>), zones (List\<String\>), and Review entities
- ArtisanDetailDatasource with GraphQL query on `artisan_profiles_by_pk` joining profiles, categories, zones, and reviews (limit 10 DESC)
- Repository interface + implementation + provider wiring (clean architecture)
- VerifiedBadge widget: "Vérifié" (blue info-15 bg) / "Vérifié+" (green primary-15 bg) / empty state
- ServiceListItem: service name + FCFA price with Divider
- ReviewCard: customer name, star rating, comment, tags pills, artisan reply (indented with "Réponse de l'artisan:" prefix)
- StickyBottomBar: full-width "Réserver" button, NO "Contacter" (D-11)
- ArtisanDetailScreen with 96px photo, display-2 name, badge, rating, stats row, sections (À propos, Services, Zone de service, Avis récents)
- "Réserver" navigates to `/booking/create?artisanId={id}` placeholder route (D-12)
- Loading spinner, error state with retry, and empty reviews state
- GoRouter placeholder for `/booking/create` for Phase 4

## Task Commits

Each task was committed atomically (Task 2 used TDD cycle):

1. **Task 1: Artisan detail datasource + repository** — `6dc4673` (feat)
2. **Task 2: Detail widgets (TDD)** — `cbe5030` (feat) — 4 widgets + 22 tests
3. **Task 3: Artisan detail screen** — `5159249` (feat)

## Files Created/Modified

### Domain (2 new files)
- `artisanconnect/lib/domain/entities/artisan_detail.dart` — ArtisanDetail entity with categories, zones, recentReviews
- `artisanconnect/lib/domain/entities/review.dart` — Review entity with customer name, rating, tags, comment, artisan response

### Data Layer (2 new files)
- `artisanconnect/lib/data/datasources/remote/graphql/artisan_detail_datasource.dart` — GraphQL query for artisan_profiles_by_pk
- `artisanconnect/lib/data/repositories/artisan_detail_repository_impl.dart` — Repository implementation

### Domain Interface (1 new file)
- `artisanconnect/lib/domain/repositories/artisan_detail_repository.dart` — Repository interface

### DI (1 new file)
- `artisanconnect/lib/di/artisan_detail_providers.dart` — Provider wiring for datasource and repository

### Presentation Widgets (4 new files)
- `artisanconnect/lib/presentation/widgets/search/verified_badge.dart` — Verified/Vérifié+ pill badge
- `artisanconnect/lib/presentation/widgets/search/service_list_item.dart` — Service name + FCFA price row
- `artisanconnect/lib/presentation/widgets/search/review_card.dart` — Full review display with artisan reply
- `artisanconnect/lib/presentation/widgets/search/sticky_bottom_bar.dart` — "Réserver" only bottom bar

### Screen (1 new file)
- `artisanconnect/lib/presentation/screens/search/artisan_detail_screen.dart` — Full artisan detail screen replacing placeholder

### Modified Files (2)
- `artisanconnect/lib/core/constants/app_strings.dart` — Added artisanResponsePrefix, quotePrice, noDescription, seeAllReviews, bookingPlaceholder, statBookings, statAcceptance strings
- `artisanconnect/lib/di/nav_providers.dart` — Added GoRoute for /booking/create placeholder

### Tests (5 new files)
- `artisanconnect/test/presentation/widgets/search/verified_badge_test.dart` — 6 tests
- `artisanconnect/test/presentation/widgets/search/service_list_item_test.dart` — 5 tests
- `artisanconnect/test/presentation/widgets/search/review_card_test.dart` — 7 tests
- `artisanconnect/test/presentation/widgets/search/sticky_bottom_bar_test.dart` — 4 tests
- `artisanconnect/test/presentation/screens/search/artisan_detail_screen_test.dart` — 13 tests (35 new total)

## Decisions Made

- **ConsumerWidget + FutureBuilder:** Used instead of AsyncNotifier for the read-only single-fetch detail view — simpler and avoids over-abstraction
- **formatFCFA suffix:** ServiceListItem does not duplicate "FCFA" since `formatFCFA()` already appends it (uses narrow no-break space as thousands separator via `fr_FR` locale)
- **100% acceptance rate:** Hardcoded for MVP (actual rate requires completed bookings data from the booking state machine)
- **TDD cycle:** Task 2 followed RED (test creation, compilation fails) → GREEN (widget implementation, all 22 tests pass) → no refactoring needed

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

- **formatFCFA locale behavior:** The `NumberFormat('#,###', 'fr_FR')` uses a narrow no-break space (U+202F) as thousands separator, not a regular space — adjusted widget tests to use `textContaining('FCFA')` instead of exact string matching
- **Loading state timer:** The loading test initially used a 10-second `Future.delayed` which left pending timers — fixed by using await and `pumpAndSettle` with a 1-second delay

## Known Stubs

- **100% acceptance rate:** Stats row shows hardcoded 100% acceptance rate — actual value requires Phase 4 booking data
- **"Voir tous" link:** Navigates nowhere (no-op onPressed) — full review list deferred
- **Booking route:** `/booking/create` shows a placeholder text screen — will be implemented in Phase 4

## Threat Surface Scan

No new threat surface introduced beyond what was scoped in the plan's threat model.

## Next Phase Readiness

- **Phase 3 complete** — all 3 screens implemented (Home, Search Results, Artisan Detail)
- ArtisanDetailScreen bridges to Phase 4 via `/booking/create` GoRoute
- StickyBottomBar with "Réserver" button wired and tested (no "Contacter" per D-11)
- 191 total tests passing with zero regressions
- Ready for Phase 4: Open Requests & Bookings

## Self-Check: PASSED

- All 17 created files verified on disk ✓
- All 3 task commits found in git history ✓
- Full test suite: 191/191 passing (zero regression) ✓
- flutter analyze: no new issues (only pre-existing warnings/info) ✓

---

*Phase: 03-search-discovery*
*Completed: 2026-05-21*
