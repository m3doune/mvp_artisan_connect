---
phase: 03-search-discovery
plan: 02
subsystem: ui, widgets, navigation
tags: flutter, riverpod, go_router, home-screen, category-grid, artisan-card, search

# Dependency graph
requires:
  - phase: 01-project-setup-auth-shell
    provides: HomeScreen placeholder (shell/home_screen.dart), GoRouter, theme tokens, Riverpod DI, app_strings
  - phase: 02-artisan-profile-kyc
    provides: Chip selector and zone multi-select patterns from profile widgets
  - phase: 03-search-discovery
    provides: SearchRepository, SearchFilters, ArtisanSearchResult, seed_data with 13 categories and 20 zones, LocationService
provides:
  - Home screen with greeting, search bar, zone selector, 3x4 category grid, and popular artisans section
  - ZoneSelector, CategoryGridItem, CategoryGrid, ArtisanCard widgets
  - GoRouter routes for /search and /artisan/:id (placeholder screens)
  - CategoryEmojis mapping (13 emoji per category)
affects: [03-03, 04]

# Tech tracking
tech-stack:
  added: []
  patterns:
    - ConsumerStatefulWidget with post-frame fetch for initial data loading
    - Riverpod ProviderScope override in widget tests with mocktail
    - showMenu() for zone dropdown (lightweight alternative to bottom sheet)
    - Import path migration from shell/ to search/ directory

key-files:
  created:
    - artisanconnect/lib/presentation/widgets/search/zone_selector.dart
    - artisanconnect/lib/presentation/widgets/search/category_grid_item.dart
    - artisanconnect/lib/presentation/widgets/search/category_grid.dart
    - artisanconnect/lib/presentation/screens/search/home_screen.dart
    - artisanconnect/lib/presentation/screens/search/search_results_screen.dart
    - artisanconnect/lib/presentation/screens/search/artisan_detail_screen.dart
    - artisanconnect/lib/core/constants/category_emojis.dart
    - artisanconnect/lib/presentation/widgets/search/artisan_card.dart
    - artisanconnect/test/presentation/widgets/search/zone_selector_test.dart
    - artisanconnect/test/presentation/widgets/search/category_grid_item_test.dart
    - artisanconnect/test/presentation/widgets/search/category_grid_test.dart
    - artisanconnect/test/presentation/widgets/search/artisan_card_test.dart
    - artisanconnect/test/presentation/screens/search/home_screen_test.dart
  modified:
    - artisanconnect/lib/di/nav_providers.dart
    - artisanconnect/lib/core/constants/app_strings.dart
  deleted:
    - artisanconnect/lib/presentation/screens/shell/home_screen.dart

key-decisions:
  - "HapticFeedbackHelper.accept() used for category tap and Réserver tap (maps to lightImpact per UI-11)"
  - "HapticFeedbackHelper.send() used for zone selector open (maps to selectionClick per UI-11)"
  - "Zone matching via ZoneMatcher deferred to future plan — GPS position acquired but not matched to commune"
  - "Popular artisans fetched in post-frame callback after widget init, re-fetched on zone change"
  - "showMenu() for zone dropdown instead of bottom sheet for simplicity (20 items, single-select)"
  - "Old shell/home_screen.dart deleted — replaced by search/home_screen.dart with full content"

patterns-established:
  - "Widget test pattern: ProviderScope with overrides for auth and search providers, mocktail for repository mocking"
  - "Home screen layout: SafeArea > SingleChildScrollView > Column with top bar, search, zone selector, categories, popular section"
  - "ArtisanCard as reusable Card widget for list displays — used on both Home and Search Results screens"

requirements-completed: [SRCH-01, SRCH-02, OFF-05, UI-05, UI-12]

# Metrics
duration: 6 min
completed: 2026-05-21
---

# Phase 3: Search & Discovery — Plan 02 Summary

**Home screen replacing Phase 1 placeholder with zone selector, 3x4 category grid with emoji icons, and "Populaires près de vous" section with 3 verified artisan cards — plus GoRouter routes for search results and artisan detail.**

## Performance

- **Duration:** 6 min
- **Started:** 2026-05-21T18:11:11Z
- **Completed:** 2026-05-21T18:17:39Z
- **Tasks:** 3
- **Files modified:** 16 (13 created, 2 modified, 1 deleted)

## Accomplishments

- ZoneSelector widget with location_on icon, zone name display, and dropdown menu of 20 Dakar communes via showMenu()
- CategoryGridItem widget: 56px circular ClipOval with emoji (24px) and label in caption (13px, ink-muted)
- CategoryGrid widget: GridView.count(crossAxisCount: 3) with all 13 categories sorted by sortOrder and emoji icons
- CategoryEmojis constant mapping: 13 categories to their designated emoji
- ArtisanCard widget per DESIGN.md §8.2: 48px circular photo, name+rating, verified/verified+ badge pill, category•zone, displacement fee, "Réserver" TextButton
- HomeScreen (ConsumerStatefulWidget): avatar+greeting row, search bar with placeholder, zone selector, "Catégories" header with grid, "Populaires près de vous" with 3 ArtisanCards or EmptyState, "Voir tous →" link
- GoRouter routes: /search (SearchResultsScreen placeholder with query/category/zone params) and /artisan/:id (ArtisanDetailScreen placeholder)
- GPS permission requested on first mount (D-04), fallback to manual zone selection when unavailable (D-06)
- 37 new widget tests across all widgets — 126 total tests passing (zero regression)

## Task Commits

Each task was committed atomically:

1. **Task 1: Zone selector + category grid widgets** — `9e4b828` (feat)
2. **Task 2: Artisan card widget (UI-05)** — `27c91fa` (feat)
3. **Task 3: Home screen — replace placeholder, wire popular artisans, add GoRouter routes** — `36a3a97` (feat)

## Files Created/Modified

### Widgets (4 new files)
- `artisanconnect/lib/presentation/widgets/search/zone_selector.dart` — Zone selector with dropdown menu
- `artisanconnect/lib/presentation/widgets/search/category_grid_item.dart` — 56px circular emoji icon + label
- `artisanconnect/lib/presentation/widgets/search/category_grid.dart` — 3x4 grid of all 13 categories
- `artisanconnect/lib/presentation/widgets/search/artisan_card.dart` — Compact artisan card per DESIGN.md §8.2

### Screens (3 new files)
- `artisanconnect/lib/presentation/screens/search/home_screen.dart` — Full home screen replacing Phase 1 placeholder
- `artisanconnect/lib/presentation/screens/search/search_results_screen.dart` — Placeholder for Plan 03
- `artisanconnect/lib/presentation/screens/search/artisan_detail_screen.dart` — Placeholder for Plan 04

### Navigation (1 modified)
- `artisanconnect/lib/di/nav_providers.dart` — Updated import, added /search and /artisan/:id routes

### Constants (2 files)
- `artisanconnect/lib/core/constants/category_emojis.dart` — 13 category emoji mappings
- `artisanconnect/lib/core/constants/app_strings.dart` — Added `homeGreetingPrefix` string

### Deleted
- `artisanconnect/lib/presentation/screens/shell/home_screen.dart` — Phase 1 placeholder replaced

### Tests (4 new test files)
- `artisanconnect/test/presentation/widgets/search/zone_selector_test.dart` — 6 tests
- `artisanconnect/test/presentation/widgets/search/category_grid_item_test.dart` — 4 tests
- `artisanconnect/test/presentation/widgets/search/category_grid_test.dart` — 4 tests
- `artisanconnect/test/presentation/widgets/search/artisan_card_test.dart` — 11 tests
- `artisanconnect/test/presentation/screens/search/home_screen_test.dart` — 12 tests

## Decisions Made

- **Haptic feedback mapping:** Used `HapticFeedbackHelper.accept()` for category taps and Réserver (maps to lightImpact per UI-11), `HapticFeedbackHelper.send()` for zone selector open (maps to selectionClick per UI-11)
- **Zone detection deferred:** GPS position acquired but zone matching via ZoneMatcher deferred — user can select zone manually via dropdown (D-06 compliance)
- **Popular artisans fetch timing:** Called in `addPostFrameCallback` after widget mount so the build completes before the async fetch starts
- **showMenu() for zone dropdown:** Used instead of bottom sheet for single-select with 20 items — simpler UX, fewer lines of code
- **Route structure:** /search and /artisan/:id added as top-level GoRouter routes (outside StatefulShellRoute) since they're not tab pages with bottom nav

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

None - all tasks completed successfully with all acceptance criteria verified.

## Known Stubs

- **GPS zone matching:** LocationService detects GPS position but the ZoneMatcher Haversine matching isn't wired — user sees "Sélectionner ma zone" fallback (D-06)
- **SearchResultsScreen:** Placeholder only — Plan 03 implements filters, results list, and pull-to-refresh
- **ArtisanDetailScreen:** Placeholder only — Plan 04 implements full profile, services, reviews, booking CTA

## Threat Surface Scan

None introduced beyond what was already scoped in the plan's threat model.

## Next Phase Readiness

- **Ready for Plan 3 (Search Results):** All data foundation (search repository, filters, location) in place, routes wired, ArtisanCard widget reusable
- ArtisanCard used on Home screen can be directly reused in Search Results list
- GoRouter route /search ready with query/category/zone parameter passing
- 126 total tests passing with zero regressions

## Self-Check: PASSED

- All 14 created files verified on disk ✓
- All 3 task commits found in git history ✓
- Full test suite: 126/126 passing (zero regression) ✓
- flutter analyze: no new warnings (only 5 pre-existing) ✓

---

*Phase: 03-search-discovery*
*Completed: 2026-05-21*
