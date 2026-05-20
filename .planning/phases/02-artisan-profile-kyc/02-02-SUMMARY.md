---
phase: 02-artisan-profile-kyc
plan: 02
subsystem: storage, ui
tags: [nhost-storage, image-compression, kyc, riverpod, flutter-ui]

# Dependency graph
requires:
  - phase: 02-01
    provides: KYC domain entities, GraphQL datasource, repository interfaces
provides:
  - Image compression utility (JPEG, 800px, quality 80%)
  - Nhost Storage datasource with KYC upload methods
  - KYC submission screen with 3-step photo upload flow
  - KycRepositoryImpl updated to handle photo upload + submit
affects:
  - 02-03 (KYC status screen — navigation target from submission)
  - 04-open-requests-bookings (artisan dashboards need KYC status)

# Tech tracking
tech-stack:
  added: [image, nhost_storage_dart]
  patterns:
    - "Photo upload: compress → store in memory → batch upload on submit"
    - "Storage path convention: kyc/{user_id}/{document_type}.jpg"
    - " uploads table tracking after each storage upload"

key-files:
  created:
    - lib/core/utils/image_compressor.dart
    - lib/core/utils/constants.dart
    - lib/data/datasources/remote/storage/nhost_storage_datasource.dart
    - lib/di/storage_providers.dart
    - lib/presentation/screens/kyc/kyc_submission_screen.dart
    - lib/presentation/screens/kyc/kyc_step_indicator.dart
    - lib/presentation/widgets/kyc/photo_upload_area.dart
  modified:
    - lib/data/repositories/kyc_repository_impl.dart
    - lib/di/kyc_providers.dart
    - pubspec.yaml

key-decisions:
  - "Used NhostStorageClient.uploadFiles SDK method instead of raw HTTP"
  - "Photos stored in memory until submit (D-06, D-08) — no partial saves"
  - "submitKycWithPhotos added as convenience method alongside existing submitKyc"
  - "Public URL constructed from serviceUrls.storageUrl + /files/{bucket}/{fileId}"

patterns-established:
  - "Storage datasource pattern: upload → track metadata via GraphQL → return UploadResult"
  - "Photo picker pattern: bottom sheet → pick → compress → store bytes"
  - "Step indicator pattern: completed (filled green), current (outlined green), pending (outlined gray)"

requirements-completed: [KYC-01, KYC-02, KYC-03]

# Metrics
duration: 15 min
completed: 2026-05-20
---

# Phase 02 Plan 02: KYC Document Submission Summary

**KYC photo submission flow with client-side JPEG compression (800px/80%), Nhost Storage uploads, 3-step UI with French text, and batch submit creating kyc_documents row with "pending" status**

## Performance

- **Duration:** 15 min
- **Started:** 2026-05-20T21:30:00Z
- **Completed:** 2026-05-20T21:45:00Z
- **Tasks:** 4
- **Files modified:** 9 (7 created, 2 modified)

## Accomplishments

1. Image compression utility reduces photos to ~200-400KB (JPEG, 800px max, quality 80%)
2. Nhost Storage datasource with 4 KYC-specific upload methods + generic uploadFile
3. KycRepositoryImpl updated to upload photos in parallel via Future.wait before GraphQL submit
4. KYC submission screen with 3-step indicator, dashed-border upload areas, camera/gallery picker

## Task Commits

Each task was committed atomically:

1. **Task 0: Image compression utility** - `5facc3e` (feat)
2. **Task 1: Nhost Storage datasource** - `aea58de` (feat)
3. **Task 2: KycRepositoryImpl update** - `9df6a32` (feat)
4. **Task 3: KYC submission screen** - `f7a7a99` (feat)

**Plan metadata:** pending (docs: complete plan)

## Files Created/Modified

- `lib/core/utils/constants.dart` - KYC constants (800px, quality 80%, storage paths)
- `lib/core/utils/image_compressor.dart` - compressImage + pickAndCompressImage functions
- `lib/data/datasources/remote/storage/nhost_storage_datasource.dart` - NhostStorageDatasource with 4 KYC upload methods
- `lib/di/storage_providers.dart` - nhostStorageProvider Riverpod provider
- `lib/data/repositories/kyc_repository_impl.dart` - Updated with NhostStorageDatasource + submitKycWithPhotos
- `lib/di/kyc_providers.dart` - Updated to wire both GraphQL and Storage datasources
- `lib/presentation/screens/kyc/kyc_submission_screen.dart` - 3-step KYC screen with photo upload
- `lib/presentation/screens/kyc/kyc_step_indicator.dart` - Step progress indicator widget
- `lib/presentation/widgets/kyc/photo_upload_area.dart` - Dashed-border upload area with picker

## Decisions Made

- Used NhostStorageClient.uploadFiles SDK method (not raw HTTP) — cleaner API with multipart support
- Photos stored in memory until submit (per D-06, D-08 decisions) — simpler state management, no partial saves
- Added submitKycWithPhotos as a new convenience method rather than changing existing submitKyc signature — backward compatible with existing interface
- Public URL constructed from serviceUrls.storageUrl — SDK doesn't expose getPublicUrl method

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Nhost SDK API mismatch**
- **Found during:** Task 1 (Nhost Storage datasource)
- **Issue:** Plan referenced `nhost.storage.uploadFile()` and `nhost.storage.getPublicUrl()` which don't exist in nhost_storage_dart 2.2.0
- **Fix:** Used `nhost.storage.uploadFiles()` (multipart batch API) and constructed public URL manually from `serviceUrls.storageUrl`
- **Files modified:** lib/data/datasources/remote/storage/nhost_storage_datasource.dart
- **Verification:** flutter analyze passes, correct SDK method signatures used
- **Committed in:** aea58de (Task 1 commit)

**2. [Rule 3 - Blocking] Missing nhost_storage_dart dependency**
- **Found during:** Task 1 (Nhost Storage datasource)
- **Issue:** Direct import of nhost_storage_dart types (FileData, UploadFileMetadata) not available through nhost_flutter_auth re-exports
- **Fix:** Added nhost_storage_dart: ^2.2.0 to pubspec.yaml
- **Files modified:** pubspec.yaml
- **Verification:** flutter analyze passes with no dependency warnings
- **Committed in:** aea58de (Task 1 commit)

---

**Total deviations:** 2 auto-fixed (2 blocking)
**Impact on plan:** Both auto-fixes required for SDK compatibility. No scope creep.

## Issues Encountered

- Nhost SDK v5.8.0/nhost_storage_dart v2.2.0 API differs from plan's pseudo-code — uploadFiles is the recommended method, uploadBytes is deprecated. No getPublicUrl method exists.
- PrimaryButton requires non-nullable VoidCallback — used empty callback for disabled state instead of null

## Known Stubs

| Stub | File | Reason |
|------|------|--------|
| Navigation to KYC status screen | kyc_submission_screen.dart _submitKyc() | Status screen created in Plan 03 — currently pops back to profile |
| submitKycWithPhotos not wired to interface | kyc_repository_impl.dart | New convenience method; interface (KycRepository) unchanged to avoid breaking Plan 01 |

## Next Phase Readiness

- KYC submission flow complete — artisan can upload 3 required photos + optional diplomas
- Photos compressed client-side before upload (bandwidth + storage optimization per D-04)
- Storage uploads tracked in uploads table with correct purpose values
- KYC status screen (Plan 03) is the next navigation target — stub navigation currently pops back
- Requirements KYC-01, KYC-02, KYC-03 fulfilled

---
*Phase: 02-artisan-profile-kyc*
*Completed: 2026-05-20*

## Self-Check: PASSED

All 9 files verified on disk. All 5 commits (4 task + 1 docs) verified in git log.
