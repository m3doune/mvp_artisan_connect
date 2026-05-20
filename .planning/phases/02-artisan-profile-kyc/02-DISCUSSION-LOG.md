# Phase 02: Artisan Profile + KYC + Admin Review - Discussion Log

**Date:** 2026-05-20
**Mode:** Default (interactive)

## Gray Areas Discussed

### 1. Profile Completeness Gating
**Question:** Should the artisan profile require all fields to be filled before KYC submission, or allow save-as-draft?
**Options:**
- All fields required before KYC (Recommended) ✓
- Save as draft, complete before KYC
- Minimal required, rest optional

**Decision:** All fields required before KYC. Simpler validation, ensures complete profiles.

### 2. KYC Photo Capture Flow
**Question:** For KYC photos, should users be able to take a photo with camera, upload from gallery, or both? And given the 1GB Nhost storage limit, should we compress before upload?
**Options:**
- Camera + gallery, with compression (Recommended) ✓
- Camera only, with compression
- Camera + gallery, no compression

**Decision:** Both camera and gallery upload with client-side compression.

**Follow-up:** What compression settings for KYC photos?
**Options:**
- JPEG, max 800px, quality 80% (Recommended) ✓
- JPEG, max 1200px, quality 90%
- JPEG, max 600px, quality 70%

**Decision:** JPEG, max 800px, quality 80% (~200-400KB per photo). Good balance of quality and size for ID verification.

### 3. KYC Submission Timing
**Question:** Should KYC require all 3 photos in one flow, or allow step-by-step with save-between?
**Options:**
- All 3 at once (Recommended) ✓
- Step-by-step with auto-save
- Independent uploads, submit when ready

**Decision:** All 3 photos in a single flow, then submit once. Simpler state management, no partial submission state.

### 4. Category/Zone Selection UX
**Question:** For category selection: 13 categories total. Should artisans select via chips with a max limit, or search?
**Options:**
- Chip multi-select, max 3 (Recommended) ✓
- Search/type-ahead, unlimited
- Chip multi-select, no limit

**Decision:** Chip multi-select, max 3 categories.

**Follow-up:** For zone selection: 20 Dakar communes. Single zone or multiple? Dropdown or searchable?
**Options:**
- Single dropdown (Recommended)
- Multi-select dropdown, max 3 ✓
- Searchable dropdown, single select

**Decision:** Multi-select dropdown, max 3 zones.

### 5. Limited Access Behavior
**Question:** What can a user with 'limited access' (pre-KYC approved) do? They signed up as customer but started artisan onboarding.
**Options:**
- Browse + book as customer (Recommended) ✓
- Browse only, no actions
- Full customer + receive requests

**Decision:** Pre-KYC users can browse artisans and create bookings as a customer, but cannot receive open requests or appear in search results.

## Deferred Ideas

None — discussion stayed within phase scope.

---

*Phase: 02-Artisan Profile + KYC + Admin Review*
*Discussion completed: 2026-05-20*
