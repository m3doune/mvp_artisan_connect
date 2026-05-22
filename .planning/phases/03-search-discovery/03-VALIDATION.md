---
phase: 3
slug: 03-search-discovery
status: validated
nyquist_compliant: true
wave_0_complete: true
created: 2026-05-22
---

# Phase 3 — Search & Discovery (Validation Strategy)

> Nyquist validation contract for Phase 3.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | flutter_test + mocktail |
| **Config file** | `artisanconnect/pubspec.yaml` (dev_dependencies) |
| **Quick run command** | `cd artisanconnect && flutter test {test_path} --reporter compact` |
| **Full suite command** | `cd artisanconnect && flutter test --reporter compact` |
| **Estimated runtime** | ~12s |

---

## Sampling Rate

- **After every task commit:** Run specific test file for that task
- **After every plan wave:** Run `flutter test test/domain/entities/ test/services/ test/core/ test/data/repositories/ test/presentation/ --reporter compact`
- **Before `/gsd-verify-work`:** Full suite must be green
- **Max feedback latency:** ~12s

---

## Per-Task Verification Map

### Plan 01 — Search Data Foundation (9h 55m)

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 03-01-01 | 01 | 1 | OFF-05 | T-03-04 | Isar caches static seed data only — re-seed from GraphQL on restart | unit | `flutter test test/domain/entities/zone_test.dart test/domain/entities/category_test.dart test/core/constants/seed_data_test.dart test/data/repositories/static_data_repository_impl_test.dart --reporter compact` | ✅ | ✅ green |
| 03-01-02 | 01 | 1 | SRCH-02, D-04, D-05, D-06, D-07 | T-03-01 | GPS permission only on first zone action (D-04); coords never stored — only resolved to zone name | unit | `flutter test test/services/location_service_test.dart test/core/utils/zone_matcher_test.dart --reporter compact` | ✅ | ✅ green |
| 03-01-03 | 01 | 1 | SRCH-01, SRCH-02, SRCH-03, SRCH-04, SRCH-05, SRCH-06, SRCH-07 | T-03-02, T-03-03 | Hasura permissions enforce approved-only; client filter is defense-in-depth | unit | `flutter test test/domain/entities/artisan_search_result_test.dart test/domain/entities/search_filters_test.dart test/data/repositories/search_repository_impl_test.dart test/data/datasources/remote/graphql/search_graphql_datasource_test.dart --reporter compact` | ✅ | ✅ green |

### Plan 02 — Home Screen (6 min)

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 03-02-01 | 02 | 2 | SRCH-01, SRCH-02 | — | Zone selection via dropdown (D-06); category tap navigates with slug param | widget | `flutter test test/presentation/widgets/search/zone_selector_test.dart test/presentation/widgets/search/category_grid_item_test.dart test/presentation/widgets/search/category_grid_test.dart --reporter compact` | ✅ | ✅ green |
| 03-02-02 | 02 | 2 | UI-05, D-03 | — | ArtisanCard shows public data only — no PII beyond name/avatar/rating | widget | `flutter test test/presentation/widgets/search/artisan_card_test.dart --reporter compact` | ✅ | ✅ green |
| 03-02-03 | 02 | 2 | SRCH-01, SRCH-02, OFF-05, UI-12 | T-03-05 | GPS permission only on first zone-dependent action (D-04); not persisted between sessions (D-05) | widget | `flutter test test/presentation/screens/search/home_screen_test.dart --reporter compact` | ✅ | ✅ green |

### Plan 03 — Search Results (12 min)

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 03-03-01 | 03 | 3 | SRCH-03, SRCH-04 | — | Filter chips manage client-side state only — no server writes | widget | `flutter test test/presentation/widgets/search/filter_chip_test.dart test/presentation/widgets/search/rating_display_test.dart --reporter compact` | ✅ | ✅ green |
| 03-03-02 | 03 | 3 | SRCH-07, OFF-04, D-09, D-10 | T-03-08 | Cache key includes all filter params; 1h TTL limits stale data exposure | unit | `flutter test test/presentation/screens/search/search_results_notifier_test.dart --reporter compact` | ✅ | ✅ green |
| 03-03-03 | 03 | 3 | SRCH-01, SRCH-02, SRCH-03, SRCH-04, SRCH-05, SRCH-07, UI-09, UI-12 | T-03-09, T-03-10 | Search shows public data only; pagination bounded at 20/page (SRCH-07) | widget | `flutter test test/presentation/screens/search/search_results_screen_test.dart --reporter compact` | ✅ | ✅ green |

### Plan 04 — Artisan Detail (5 min)

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 03-04-01 | 04 | 3 | PROF-04 | T-03-11 | Hasura permissions enforce approved-only readable by `user` role; reviews filtered by is_public | unit | `flutter test test/data/datasources/remote/graphql/search_graphql_datasource_test.dart --reporter compact` | ✅ | ✅ green |
| 03-04-02 | 04 | 3 | UI-05, PROF-04 | T-03-13 | Reviews are read-only display; artisan response limited to 300 chars by schema | widget | `flutter test test/presentation/widgets/search/verified_badge_test.dart test/presentation/widgets/search/service_list_item_test.dart test/presentation/widgets/search/review_card_test.dart test/presentation/widgets/search/sticky_bottom_bar_test.dart --reporter compact` | ✅ | ✅ green |
| 03-04-03 | 04 | 3 | PROF-04, D-11, D-12 | T-03-12 | artisanId validated as UUID before booking route; "Contacter" hidden entirely (D-11) | widget | `flutter test test/presentation/screens/search/artisan_detail_screen_test.dart --reporter compact` | ✅ | ✅ green |

---

## Nyquist Compliance Summary

| Metric | Count |
|--------|-------|
| Total requirements | 13 |
| COVERED | 13 |
| PARTIAL | 0 |
| MISSING | 0 |

### Requirements Detail

| Requirement | Status | Test Coverage |
|-------------|--------|---------------|
| SRCH-01 (Category filter) | ✅ COVERED | search_filters_test, category_grid_test, search_results_screen_test, search_graphql_datasource_test |
| SRCH-02 (Zone filter) | ✅ COVERED | location_service_test, zone_matcher_test, zone_selector_test, home_screen_test, search_graphql_datasource_test |
| SRCH-03 (Rating filter) | ✅ COVERED | search_filters_test, filter_chip_test, search_results_screen_test, search_graphql_datasource_test |
| SRCH-04 (Fee filter) | ✅ COVERED | search_filters_test, search_results_screen_test, search_graphql_datasource_test |
| SRCH-05 (Relevance score) | ✅ COVERED | artisan_search_result_test (4 tests matching D-13 formula) |
| SRCH-06 (Full-text search) | ✅ COVERED | search_graphql_datasource_test (38 tests covering all query builder behaviors) |
| SRCH-07 (Pagination) | ✅ COVERED | search_filters_test, search_results_notifier_test, search_results_screen_test, search_graphql_datasource_test |
| UI-05 (Artisan card) | ✅ COVERED | artisan_card_test (11 tests), verified_badge_test, service_list_item_test |
| UI-09 (Pull-to-refresh) | ✅ COVERED | search_results_screen_test |
| UI-12 (Empty states) | ✅ COVERED | home_screen_test, search_results_screen_test |
| OFF-04 (Offline cache) | ✅ COVERED | search_results_notifier_test (7 tests — 1h TTL, stale detection, background refresh) |
| OFF-05 (Static data) | ✅ COVERED | static_data_repository_impl_test, seed_data_test |
| PROF-04 (Profile display) | ✅ COVERED | artisan_detail_screen_test (13 tests), review_card_test |

---

## Manual-Only Verifications

All phase behaviors have automated verification.

---

## Validation Audit 2026-05-22

| Metric | Count |
|--------|-------|
| Gaps found | 1 |
| Resolved | 1 |
| Escalated | 0 |

**Gap resolved:** SRCH-06 (SearchGraphqlDatasource query builder) — 38 tests created covering all filter clauses, full-text search, pagination, ordering, query escaping, and edge cases.

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify commands
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] All MISSING references resolved
- [x] No watch-mode flags
- [x] Feedback latency < 15s
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** approved 2026-05-22
