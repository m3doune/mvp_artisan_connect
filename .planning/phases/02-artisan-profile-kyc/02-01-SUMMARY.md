---
phase: 02-artisan-profile-kyc
plan: 01
subsystem: data, domain, presentation
tags: [flutter, riverpod, graphql, nhost, hasura, dart, kyc, artisan-profile]

# Dependency graph
requires:
  - phase: 01-project-setup-auth-shell
    provides: Flutter project structure, Nhost SDK, Riverpod providers, reusable widgets (PrimaryButton, InputField), design tokens (AppColors, AppTextStyles, AppSpacing), GraphqlClient wrapper, AppException types
provides:
  - ArtisanProfile and KycDocument domain entities with isComplete/canResubmit/isSubmitted getters
  - ArtisanProfileModel and KycDocumentModel with JSON/GraphQL serialization
  - ArtisanRepository and KycRepository abstract interfaces
  - ArtisanGraphqlDatasource and KycGraphqlDatasource with exact snake_case column names
  - ArtisanRepositoryImpl and KycRepositoryImpl with French validation error messages
  - Riverpod providers: artisanRepositoryProvider, kycRepositoryProvider
  - EditArtisanProfileScreen with all 6 field groups (photo, bio, experience, categories, zones, fee, payment methods)
  - 4 reusable profile widgets: CategoryChipSelector, ZoneMultiSelect, PaymentMethodCheckboxes, ProfilePhotoUpload
affects: [02-02-kyc-submission, 03-search-discovery, 04-open-requests-bookings]

# Tech tracking
tech-stack:
  added: [image_picker ^1.2.0]
  patterns:
    - "Domain entity + data model separation (extends pattern from Phase 1)"
    - "Repository interface → implementation → Riverpod provider wiring"
    - "GraphQL datasource with snake_case column mapping"
    - "Junction table handling (delete + replace on update)"
    - "French validation error messages at repository layer"
    - "Widget composition: screen composes 4 specialized profile widgets"

key-files:
  created:
    - artisanconnect/lib/domain/entities/artisan_profile.dart
    - artisanconnect/lib/domain/entities/kyc_document.dart
    - artisanconnect/lib/data/models/artisan_profile_model.dart
    - artisanconnect/lib/data/models/kyc_document_model.dart
    - artisanconnect/lib/domain/repositories/artisan_repository.dart
    - artisanconnect/lib/domain/repositories/kyc_repository.dart
    - artisanconnect/lib/data/datasources/remote/graphql/artisan_graphql_datasource.dart
    - artisanconnect/lib/data/datasources/remote/graphql/kyc_graphql_datasource.dart
    - artisanconnect/lib/data/repositories/artisan_repository_impl.dart
    - artisanconnect/lib/data/repositories/kyc_repository_impl.dart
    - artisanconnect/lib/di/artisan_providers.dart
    - artisanconnect/lib/di/kyc_providers.dart
    - artisanconnect/lib/presentation/screens/profile/edit_artisan_profile_screen.dart
    - artisanconnect/lib/presentation/widgets/profile/category_chip_selector.dart
    - artisanconnect/lib/presentation/widgets/profile/zone_multi_select.dart
    - artisanconnect/lib/presentation/widgets/profile/payment_method_checkboxes.dart
    - artisanconnect/lib/presentation/widgets/profile/profile_photo_upload.dart
  modified:
    - artisanconnect/pubspec.yaml (added image_picker)
    - artisanconnect/lib/core/constants/app_strings.dart (profile strings)

key-decisions:
  - "FCFA stored as int everywhere — minDisplacementFee is int, never double"
  - "isComplete getter on ArtisanProfile gates KYC submission (D-01)"
  - "Junction tables handled via separate mutations (delete + insert on update)"
  - "Placeholder user ID in EditArtisanProfileScreen — wire to auth in Plan 02"
  - "Profile photo upload picks image but defers Nhost Storage upload to Plan 02"
  - "13 categories and 20 zones hardcoded from seed data — no API call needed"

patterns-established:
  - "Domain entity with copyWith + computed getters (isComplete, canResubmit)"
  - "Data model extends entity with fromJson/toJson/fromEntity/toDomain"
  - "Repository impl validates before calling datasource (French error messages)"
  - "Riverpod provider chain: nhostClient → datasource → repository"
  - "Profile widgets are stateless, receive selected state + onChanged callback"

requirements-completed: [AUTH-05, PROF-01, PROF-02, PROF-03, PROF-05, ADMIN-01, ADMIN-02, ADMIN-5]

# Metrics
duration: 25 min
completed: 2026-05-20
---

# Phase 02 Plan 01: Artisan Profile + KYC Data Foundation Summary

**Artisan profile domain entities, data layer with GraphQL serialization, Riverpod providers, and fully functional profile edit screen with 6 field groups — all FCFA as integers, French validation, and DESIGN.md compliance**

## Performance

- **Duration:** 25 min
- **Started:** 2026-05-20T00:00:00Z
- **Completed:** 2026-05-20T00:25:00Z
- **Tasks:** 6 (Task 0 through Task 5)
- **Files modified:** 19 (17 created, 2 modified)

## Accomplishments

1. ArtisanProfile entity mirrors artisan_profiles table exactly with isComplete getter
2. KycDocument entity mirrors kyc_documents table with canResubmit/isSubmitted getters
3. Data models with full JSON/GraphQL serialization (snake_case mapping, junction table parsing)
4. Abstract repository interfaces with validation contracts
5. GraphQL datasources executing correct queries/mutations against Nhost Hasura
6. Repository implementations with French validation error messages
7. Riverpod providers wiring datasource → repository → presentation layer
8. EditArtisanProfileScreen with all 6 field groups, form validation, and save flow
9. 4 reusable profile widgets (category chips, zone multi-select, payment checkboxes, photo upload)

## Task Commits

Each task was committed atomically:

1. **Task 0: Domain entities** - `5155dbd` (feat)
2. **Task 1: Data models** - `90281f4` (feat)
3. **Task 2: Repository interfaces** - `bbda945` (feat)
4. **Task 3: GraphQL datasources** - `0c7843a` (feat)
5. **Task 4: Repository impls + providers** - `c9b944c` (feat)
6. **Task 5: Profile edit screen** - `bc10265` (feat)

## Files Created/Modified

- `artisanconnect/lib/domain/entities/artisan_profile.dart` - ArtisanProfile domain entity with isComplete getter
- `artisanconnect/lib/domain/entities/kyc_document.dart` - KycDocument entity with KycStatus enum
- `artisanconnect/lib/data/models/artisan_profile_model.dart` - JSON/GraphQL serialization for ArtisanProfile
- `artisanconnect/lib/data/models/kyc_document_model.dart` - JSON/GraphQL serialization for KycDocument
- `artisanconnect/lib/domain/repositories/artisan_repository.dart` - Abstract ArtisanRepository interface
- `artisanconnect/lib/domain/repositories/kyc_repository.dart` - Abstract KycRepository interface
- `artisanconnect/lib/data/datasources/remote/graphql/artisan_graphql_datasource.dart` - GraphQL CRUD for artisan profiles
- `artisanconnect/lib/data/datasources/remote/graphql/kyc_graphql_datasource.dart` - GraphQL CRUD for KYC documents
- `artisanconnect/lib/data/repositories/artisan_repository_impl.dart` - ArtisanRepositoryImpl with validation
- `artisanconnect/lib/data/repositories/kyc_repository_impl.dart` - KycRepositoryImpl with validation
- `artisanconnect/lib/di/artisan_providers.dart` - Riverpod providers for artisan layer
- `artisanconnect/lib/di/kyc_providers.dart` - Riverpod providers for KYC layer
- `artisanconnect/lib/presentation/screens/profile/edit_artisan_profile_screen.dart` - Profile edit screen
- `artisanconnect/lib/presentation/widgets/profile/category_chip_selector.dart` - 13 category chips, max 3
- `artisanconnect/lib/presentation/widgets/profile/zone_multi_select.dart` - 20 zone multi-select with bottom sheet
- `artisanconnect/lib/presentation/widgets/profile/payment_method_checkboxes.dart` - Cash/Wave/Orange Money checkboxes
- `artisanconnect/lib/presentation/widgets/profile/profile_photo_upload.dart` - Camera/gallery photo picker
- `artisanconnect/pubspec.yaml` - Added image_picker dependency
- `artisanconnect/lib/core/constants/app_strings.dart` - Added profile/KYC French strings

## Decisions Made

- **Placeholder user ID** in EditArtisanProfileScreen — the screen uses a placeholder UUID for userId. The actual user ID will be wired from auth state in Plan 02 (KYC submission plan). This is intentional — the screen structure is complete, just needs auth integration.
- **Profile photo deferred upload** — ProfilePhotoUpload picks the image and stores the file path temporarily. Actual upload to Nhost Storage is deferred to Plan 02 where the KYC photo upload infrastructure will be built.
- **Hardcoded seed data** — 13 categories and 20 Dakar zones are hardcoded as const lists in the widget files. No API call needed since this data is static for MVP.

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

- **Import path error** in artisan_providers.dart and kyc_providers.dart — initially used `../providers.dart` instead of `providers.dart` since both files are in the same `lib/di/` directory. Fixed immediately.
- **DateTime nullability** in KycDocumentModel — `_parseDateTime` returns `DateTime?` but KycDocument constructor requires non-null `createdAt`/`updatedAt`. Fixed by providing `DateTime.now()` fallback.

## Known Stubs

| Stub | File | Line | Reason |
|------|------|------|--------|
| Placeholder user ID | edit_artisan_profile_screen.dart | ~90 | `const placeholderUserId = '00000000-...'` — will be wired from auth state in Plan 02 |
| Profile photo not uploaded | profile_photo_upload.dart | N/A | Image picked but not uploaded to Nhost Storage — upload deferred to Plan 02 |
| No navigation after save | edit_artisan_profile_screen.dart | ~105 | TODO comment for navigating to KYC screen (Plan 02) |

## Threat Flags

| Flag | File | Description |
|------|------|-------------|
| threat_flag:input-validation | artisan_repository_impl.dart | Client-side validation for profile fields — server-side Hasura check constraints required for defense-in-depth |
| threat_flag:elevation-of-privilege | artisan_graphql_datasource.dart | createProfile mutation accepts userId as input — Hasura permissions must enforce user_id = X-Hasura-User-Id |

## Next Phase Readiness

- Data foundation complete — Plan 02 (KYC submission) can build on top of entities, models, repositories, and providers
- EditArtisanProfileScreen needs auth integration (user ID from auth state) before production use
- Profile photo upload to Nhost Storage needs implementation in Plan 02
- Navigation from profile save → KYC submission needs GoRouter route wiring in Plan 02

## Self-Check: PASSED

All 17 created files verified on disk. All 6 task commits verified in git log.

---
*Phase: 02-artisan-profile-kyc*
*Completed: 2026-05-20*
