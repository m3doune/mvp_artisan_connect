# Roadmap: ArtisanConnect

**Created:** 2026-05-19
**Core Value:** Trust in the informal home-services market — verified artisans, transparent pricing, and community ratings so customers can book with confidence.
**Granularity:** Fine
**Mode:** Vertical MVP (each phase delivers end-to-end user capability)

---

## Phase 1: Project Setup + Auth + Shell
**Goal:** User can sign in with Google, complete onboarding, and see the app shell with bottom navigation.

**Requirements:** AUTH-01, AUTH-02, AUTH-03, AUTH-04, NOTF-08, UI-01, UI-02, UI-03, UI-04, UI-11, UI-12, UI-13

**Success Criteria:**
1. User taps "Continue with Google" → signs in → sees onboarding screen
2. New user enters phone, name, selects role → lands on home screen
3. Returning user skips onboarding → lands on home screen
4. Bottom nav shows 4 tabs (Home, Activity, Messages, Profile) with correct active/inactive states
5. App launches in < 2 seconds with dark theme, Inter font, green accent
6. FCM token captured and stored in profiles on login

**Depends on:** None (first phase)

**Plans:** 3 plans

Plans:
- [x] 01-01-PLAN.md — Flutter project setup, dependencies, theme integration, core utilities
- [x] 01-02-PLAN.md — Auth system: Google OAuth, Riverpod providers, GoRouter routing, FCM token
- [x] 01-03-PLAN.md — App shell: sign-in, onboarding, 4-tab bottom nav, empty states

---

## Phase 2: Artisan Profile + KYC + Admin Review
**Goal:** Customer can activate artisan role by completing profile and submitting KYC documents. Admin can review KYC via Forest Admin.

**Requirements:** AUTH-05, PROF-01, PROF-02, PROF-03, PROF-04, PROF-05, KYC-01, KYC-02, KYC-03, KYC-04, KYC-05, KYC-06, NOTF-04, ADMIN-01, ADMIN-02, ADMIN-05

**Success Criteria:**
1. Customer navigates to profile → sees "Become an Artisan" CTA
2. Artisan fills bio, experience, displacement fee, payment methods, selects categories/zones
3. Artisan uploads 3 required KYC photos + optional diplomas → status shows "pending"
4. Admin sees pending KYC in Forest Admin → approves → artisan gets `is_verified = true` + push notification
5. Admin rejects KYC with reason → artisan sees rejection + can resubmit
6. Artisan with limited access (pre-KYC) can browse but cannot receive open requests

**Depends on:** Phase 1 (auth + profile screen)

Plans:
- [x] 02-01-PLAN.md — Artisan profile activation: domain entities, data layer, Riverpod providers, profile edit screen
- [x] 02-02-PLAN.md — KYC submission: image compression, Nhost Storage datasource, 3-step photo upload screen
- [x] 02-03-PLAN.md — KYC status screen, GraphQL subscription, FCM notification handling, navigation wiring

---

## Phase 3: Search & Discovery
**Goal:** Customer can search and filter artisans by category, zone, rating, and fee. Results sorted by relevance score.

**Requirements:** SRCH-01, SRCH-02, SRCH-03, SRCH-04, SRCH-05, SRCH-06, SRCH-07, OFF-05, UI-05, UI-09

**Success Criteria:**
1. Home screen shows category grid + search bar
2. Tapping a category → shows artisan list filtered by category + user's zone
3. GPS auto-detects zone; if unavailable → dropdown of 20 Dakar communes
4. Filters (rating min, fee max) work and update results
5. Results show artisan cards with photo, name, badge, rating, category, zone, fee
6. Search results support pull-to-refresh
7. Zones/categories cached offline as static data

**Depends on:** Phase 2 (artisan profiles must exist to search)

**Plans:** 4 plans

Plans:
- [ ] 03-01-PLAN.md — Static data layer, GPS zone detection, search domain + GraphQL datasource, relevance scoring
- [ ] 03-02-PLAN.md — Home screen: zone selector, category grid, popular artisans, GoRouter navigation
- [ ] 03-03-PLAN.md — Search results: filter chips, paginated list, pull-to-refresh, 1h cache
- [ ] 03-04-PLAN.md — Artisan detail: full profile, reviews, sticky bottom bar with "Réserver"

---

## Phase 4: Open Requests + Direct Bookings
**Goal:** Customer can post open requests or book artisans directly. Artisans receive notifications and can accept/reject bookings.

**Requirements:** REQ-01, REQ-02, REQ-03, REQ-04, REQ-05, REQ-06, BK-01, BK-02, BK-03, BK-04, BK-05, BK-06, BK-07, NOTF-01, NOTF-02, UI-06, UI-10

**Success Criteria:**
1. Customer creates open request (category + description + zone + urgency) → artisans in zone get push notification
2. Artisan sees open requests in their zone dashboard → can apply
3. Customer sees applications → selects an artisan
4. Customer books artisan directly (date/time + description) → artisan gets notification
5. Artisan accepts/rejects booking → customer notified → state updates
6. Pending booking auto-cancels after 24h (Hasura cron function)
7. Open request expires after 48h
8. Either party cancels accepted booking with reason → tracked
9. Booking cards show date/time, status pill, action buttons
10. Swipe actions on incoming requests (accept/decline)

**Depends on:** Phase 3 (search to find artisans), Phase 2 (artisan profiles)

---

## Phase 5: Chat + Voice Calls
**Goal:** Users can communicate via text/audio messages and P2P voice calls after a booking is accepted.

**Requirements:** BK-08, BK-09, CHAT-01, CHAT-02, CHAT-03, CHAT-04, CHAT-05, CHAT-06, CHAT-07, CALL-01, CALL-02, CALL-03, NOTF-03, NOTF-07, UI-07, UI-08

**Success Criteria:**
1. Chat tab shows conversation list → tapping opens chat screen
2. User sends text message → appears in green bubble (sent) / surface-2 (received)
3. User records and sends voice message → waveform + duration + play button
4. Chat is blocked until booking accepted or open request has candidate
5. Messages written to Nhost Postgres + ConnectyCube (dual-write)
6. Offline messages queue in Isar → sync on reconnect
7. Artisan toggles "EN LIGNE" / "HORS LIGNE" with haptic feedback
8. P2P voice call initiates after booking accepted → incoming call notification
9. Calls blocked before booking accepted or after completed/cancelled
10. Admin can read messages in Forest Admin for dispute cases

**Depends on:** Phase 4 (bookings must exist to gate chat/calls)

---

## Phase 6: Reviews + Offline Mode
**Goal:** Customer can review completed bookings. App works offline with cached data and sync on reconnect.

**Requirements:** REV-01, REV-02, REV-03, REV-04, REV-05, REV-06, NOTF-05, OFF-01, OFF-02, OFF-03, OFF-04, OFF-06, OFF-07, ADMIN-06

**Success Criteria:**
1. After booking `completed` → customer gets push notification + can leave review
2. Review screen: rating (1-5 stars), tag selection, optional comment (500 char limit), optional photos (max 3)
3. Review shows customer name (non-anonymous)
4. Artisan can reply once (300 char limit)
5. Average rating updates automatically (Postgres trigger, 12-month window)
6. Admin can delete review in dispute cases via Forest Admin
7. User profile, upcoming bookings (30 days), recent conversations (50 messages) cached in Isar
8. Offline: user can view cached data → actions queue → sync on reconnect
9. Delta sync fetches `updated_at > last_sync_timestamp`

**Depends on:** Phase 5 (chat), Phase 4 (bookings must reach `completed`)

---

## Phase 7: Disputes + Blocking + Safety
**Goal:** Users can report disputes and block other users. Admin resolves disputes via Forest Admin.

**Requirements:** DISP-01, DISP-02, DISP-03, DISP-04, DISP-05, DISP-06, NOTF-06, ADMIN-03, ADMIN-04

**Success Criteria:**
1. User can create dispute report (reason from list + description + evidence photos) linked to booking
2. Dispute creates push notification to admin
3. Admin views dispute in Forest Admin → sees chat history, booking details, photos
4. Admin resolves: `resolved` (sanction) or `dismissed` (not founded) → both parties notified
5. User can block another user (reason required: inappropriate behavior, harassment, scam, other)
6. Blocked user cannot see blocker's profile, send messages, respond to requests, or call
7. No notification sent to blocked user
8. Block list enforced at data layer (Hasura permissions)

**Depends on:** Phase 5 (chat + calls to block), Phase 4 (bookings to dispute)

---

## Phase Summary

| Phase | Name | Requirements | Key Deliverable |
|-------|------|--------------|-----------------|
| 1 | Project Setup + Auth + Shell | 12 | Google login, onboarding, app shell | 3 |
| 2 | Artisan Profile + KYC | 16 | KYC submission + admin review flow |
| 3 | Search & Discovery | 9 | Artisan search with filters + relevance |
| 4 | Open Requests + Bookings | 15 | Request posting + booking state machine |
| 5 | Chat + Voice Calls | 16 | Dual-write messaging + P2P calls |
| 6 | Reviews + Offline | 13 | Rating system + offline cache + sync |
| 7 | Disputes + Blocking | 9 | Safety features + admin resolution |

**Total:** 7 phases | 79 v1 requirements mapped | 0 unmapped ✓

---
*Roadmap created: 2026-05-19*
