# Requirements: ArtisanConnect

**Defined:** 2026-05-19
**Core Value:** Trust in the informal home-services market — verified artisans, transparent pricing, and community ratings so customers can book with confidence.

## v1 Requirements

### Authentication & Onboarding

- [ ] **AUTH-01**: User can sign in with Google OAuth (Nhost Auth)
- [ ] **AUTH-02**: New user completes onboarding (phone, first name, last name, role selection)
- [ ] **AUTH-03**: User role defaults to `customer` after signup
- [ ] **AUTH-04**: User session persists across app restarts (JWT refresh)
- [ ] **AUTH-05**: Artisan onboarding is 2-step: Google Auth → limited access, then profile + KYC → full access

### Profiles

- [ ] **PROF-01**: User can view and edit their profile (name, phone, avatar)
- [ ] **PROF-02**: User can set preferred language (default `fr`, ready for `wo`)
- [ ] **PROF-03**: User can toggle notification preferences
- [ ] **PROF-04**: User can view other users' profiles (artisan profiles are public)
- [ ] **PROF-05**: Artisan can activate artisan role by completing profile + submitting KYC

### KYC Verification

- [ ] **KYC-01**: Artisan can upload 3 KYC documents (ID photo, professional card, selfie)
- [ ] **KYC-02**: Artisan can optionally upload diploma photos for Vérifié+ badge
- [ ] **KYC-03**: KYC submission creates `pending` status for admin review
- [ ] **KYC-04**: Admin can approve/reject KYC via Forest Admin with rejection reason
- [ ] **KYC-05**: Approved KYC sets `is_verified = true` on artisan profile
- [ ] **KYC-06**: Artisan can resubmit KYC after rejection

### Search & Discovery

- [ ] **SRCH-01**: Customer can search artisans by category
- [ ] **SRCH-02**: Customer can filter by zone (GPS auto-detect with manual dropdown fallback)
- [ ] **SRCH-03**: Customer can filter by minimum rating
- [ ] **SRCH-04**: Customer can filter by maximum displacement fee
- [ ] **SRCH-05**: Results sorted by relevance score: `(avg_rating × 0.5) + (is_verified × 0.3) + (is_verified_plus × 0.2)`
- [ ] **SRCH-06**: Full-text search on artisan bio + skills (Postgres tsvector)
- [ ] **SRCH-07**: Pagination at 20 results per page

### Open Requests

- [ ] **REQ-01**: Customer can create an open request (category + description + zone + urgency + optional photos)
- [ ] **REQ-02**: Open request notifies artisans in matching zone (Hasura event → FCM)
- [ ] **REQ-03**: Artisan can view open requests in their zone
- [ ] **REQ-04**: Artisan can apply to an open request
- [ ] **REQ-05**: Customer can view applications and select an artisan
- [ ] **REQ-06**: Open request auto-expires after 48h

### Bookings

- [ ] **BK-01**: Customer can create a direct booking with an artisan (date/time, description, zone)
- [ ] **BK-02**: Artisan receives booking notification
- [ ] **BK-03**: Artisan can accept or reject a booking
- [ ] **BK-04**: `pending` booking auto-cancels after 24h without response
- [ ] **BK-05**: Either party can cancel an `accepted` booking (reason required)
- [ ] **BK-06**: Customer can mark artisan as `no_show` (30min grace after scheduled time)
- [ ] **BK-07**: Booking state machine: `pending` → `accepted` → `in_progress` → `completed`
- [ ] **BK-08**: Customer can view booking history
- [ ] **BK-09**: Artisan can view booking schedule (today + this week)

### Chat

- [ ] **CHAT-01**: Users can send text messages (max 2000 chars)
- [ ] **CHAT-02**: Users can send voice messages (.m4a, max 2 min, AAC 64kbps)
- [ ] **CHAT-03**: Chat is gated: only available after booking `accepted` or open request with candidate
- [ ] **CHAT-04**: Messages dual-written: Nhost Postgres (permanent) + ConnectyCube (real-time delivery)
- [ ] **CHAT-05**: Chat history persists in Nhost Postgres (ConnectyCube 30-day retention)
- [ ] **CHAT-06**: Offline messages queue in Isar, sync on reconnect
- [ ] **CHAT-07**: Admin can read messages in dispute cases (via Forest Admin)

### Voice Calls

- [ ] **CALL-01**: Users can make P2P voice calls via ConnectyCube WebRTC
- [ ] **CALL-02**: Calls gated: only available after booking `accepted`
- [ ] **CALL-03**: Incoming call notification via ConnectyCube

### Reviews

- [ ] **REV-01**: Customer can leave a review after booking `completed` (1 per booking)
- [ ] **REV-02**: Review includes: rating (1-5), optional tags, optional comment (max 500 chars), optional photos (max 3)
- [ ] **REV-03**: Reviews are non-anonymous (customer name displayed)
- [ ] **REV-04**: Artisan can reply to a review once (max 300 chars)
- [ ] **REV-05**: Average rating calculated on last 12 months (Postgres trigger)
- [ ] **REV-06**: Only admin can delete a review (dispute resolution)

### Notifications

- [ ] **NOTF-01**: Push notification for new open request (artisans in zone)
- [ ] **NOTF-02**: Push notification for booking status change
- [ ] **NOTF-03**: Push notification for new message
- [ ] **NOTF-04**: Push notification for KYC review result
- [ ] **NOTF-05**: Push notification for new review
- [ ] **NOTF-06**: Push notification for new dispute (admin)
- [ ] **NOTF-07**: Push notification for incoming call (high priority)
- [ ] **NOTF-08**: FCM token stored in profiles, updated on each login

### Offline Mode

- [ ] **OFF-01**: User profile cached locally (Isar)
- [ ] **OFF-02**: Upcoming bookings (30 days) cached locally
- [ ] **OFF-03**: Recent conversations (50 messages) cached locally
- [ ] **OFF-04**: Recent search results cached (1h TTL)
- [ ] **OFF-05**: Zones and categories cached (static data)
- [ ] **OFF-06**: Offline message queue syncs on network reconnect
- [ ] **OFF-07**: Delta sync: fetch `where updated_at > last_sync_timestamp`

### Disputes & Blocking

- [ ] **DISP-01**: User can create a dispute report (reason + description + evidence photos)
- [ ] **DISP-02**: Dispute notifies admin (Hasura event → FCM)
- [ ] **DISP-03**: Admin can resolve dispute: `resolved` (sanction) or `dismissed` (not founded)
- [ ] **DISP-04**: User can block another user (reason required from predefined list)
- [ ] **DISP-05**: Blocked user cannot see profile, send messages, respond to requests, or call
- [ ] **DISP-06**: Blocking is unilateral — no notification to blocked user

### Admin

- [ ] **ADMIN-01**: Forest Admin dashboard connected to Nhost Postgres
- [ ] **ADMIN-02**: Admin can review KYC submissions (approve/reject)
- [ ] **ADMIN-03**: Admin can view and resolve disputes
- [ ] **ADMIN-04**: Admin can read messages in dispute context
- [ ] **ADMIN-05**: Admin can manage categories, zones, skills
- [ ] **ADMIN-06**: Admin can delete reviews in dispute cases

### UI/UX

- [ ] **UI-01**: Dark-only theme (no light mode)
- [ ] **UI-02**: Inter font family throughout
- [ ] **UI-03**: Kelly green (#00C805) accent for positive actions
- [ ] **UI-04**: Bottom navigation (4 tabs: Home, Activity, Messages, Profile)
- [ ] **UI-05**: Artisan cards with photo, name, verification badge, rating, category, zone, displacement fee
- [ ] **UI-06**: Booking cards with date/time, status pill, artisan name, action button
- [ ] **UI-07**: Chat bubbles (sent: green, received: surface-2) with audio message support
- [ ] **UI-08**: Online toggle switch for artisans (EN LIGNE / HORS LIGNE)
- [ ] **UI-09**: Pull-to-refresh on search results, activity, messages
- [ ] **UI-10**: Swipe actions on incoming requests (accept/decline)
- [ ] **UI-11**: Haptic feedback on key interactions (toggle, accept, send, error, confirm)
- [ ] **UI-12**: Empty states with illustration + action on all list screens
- [ ] **UI-13**: Respect `MediaQuery.accessibleNavigation` for reduced motion

## v2 Requirements

### Monetization

- **MON-01**: Artisan can purchase credits (1 credit = 1 open request consultation)
- **MON-02**: Artisan can subscribe to basic/premium plan
- **MON-03**: Credit balance displayed in artisan dashboard
- **MON-04**: Payment via Wave / Orange Money integration

### Enhanced Features

- **ENH-01**: Real-time GPS tracking of artisan en route
- **ENH-02**: Auto-matching algorithm for open requests
- **ENH-03**: Typing indicators in chat
- **ENH-04**: Wolof language (i18n) support
- **ENH-05**: Advanced statistics dashboard for artisans
- **ENH-06**: Expansion beyond Dakar

## Out of Scope

| Feature | Reason |
|---------|--------|
| Light theme | Dark-only for MVP — battery savings, aesthetic consistency, reduced complexity |
| Phone number verification (SMS OTP) | Cost ~$85 for 2k users, delivery issues in Senegal — V2 fallback |
| WhatsApp integration | Platform leakage, no traceability — defeats the purpose |
| Custom WebSocket chat server | Too complex for MVP — ConnectyCube handles it |
| Directus backend | Requires VPS management, weaker real-time support — Nhost is better for MVP |
| Email/password auth | Google OAuth covers >80% of target market, 1-tap onboarding |
| Payment processing in MVP | MVP is 100% free — monetization deferred to Phase 2 |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| AUTH-01 | Phase 1 | Pending |
| AUTH-02 | Phase 1 | Pending |
| AUTH-03 | Phase 1 | Pending |
| AUTH-04 | Phase 1 | Pending |
| AUTH-05 | Phase 2 | Pending |
| PROF-01 | Phase 2 | Pending |
| PROF-02 | Phase 2 | Pending |
| PROF-03 | Phase 2 | Pending |
| PROF-04 | Phase 3 | Pending |
| PROF-05 | Phase 2 | Pending |
| KYC-01 | Phase 2 | Pending |
| KYC-02 | Phase 2 | Pending |
| KYC-03 | Phase 2 | Pending |
| KYC-04 | Phase 2 | Pending |
| KYC-05 | Phase 2 | Pending |
| KYC-06 | Phase 2 | Pending |
| SRCH-01 | Phase 3 | Pending |
| SRCH-02 | Phase 3 | Pending |
| SRCH-03 | Phase 3 | Pending |
| SRCH-04 | Phase 3 | Pending |
| SRCH-05 | Phase 3 | Pending |
| SRCH-06 | Phase 3 | Pending |
| SRCH-07 | Phase 3 | Pending |
| REQ-01 | Phase 4 | Pending |
| REQ-02 | Phase 4 | Pending |
| REQ-03 | Phase 4 | Pending |
| REQ-04 | Phase 4 | Pending |
| REQ-05 | Phase 4 | Pending |
| REQ-06 | Phase 4 | Pending |
| BK-01 | Phase 4 | Pending |
| BK-02 | Phase 4 | Pending |
| BK-03 | Phase 4 | Pending |
| BK-04 | Phase 4 | Pending |
| BK-05 | Phase 4 | Pending |
| BK-06 | Phase 4 | Pending |
| BK-07 | Phase 4 | Pending |
| BK-08 | Phase 5 | Pending |
| BK-09 | Phase 5 | Pending |
| CHAT-01 | Phase 5 | Pending |
| CHAT-02 | Phase 5 | Pending |
| CHAT-03 | Phase 5 | Pending |
| CHAT-04 | Phase 5 | Pending |
| CHAT-05 | Phase 5 | Pending |
| CHAT-06 | Phase 5 | Pending |
| CHAT-07 | Phase 5 | Pending |
| CALL-01 | Phase 5 | Pending |
| CALL-02 | Phase 5 | Pending |
| CALL-03 | Phase 5 | Pending |
| REV-01 | Phase 6 | Pending |
| REV-02 | Phase 6 | Pending |
| REV-03 | Phase 6 | Pending |
| REV-04 | Phase 6 | Pending |
| REV-05 | Phase 6 | Pending |
| REV-06 | Phase 6 | Pending |
| NOTF-01 | Phase 4 | Pending |
| NOTF-02 | Phase 4 | Pending |
| NOTF-03 | Phase 5 | Pending |
| NOTF-04 | Phase 2 | Pending |
| NOTF-05 | Phase 6 | Pending |
| NOTF-06 | Phase 7 | Pending |
| NOTF-07 | Phase 5 | Pending |
| NOTF-08 | Phase 1 | Pending |
| OFF-01 | Phase 6 | Pending |
| OFF-02 | Phase 6 | Pending |
| OFF-03 | Phase 6 | Pending |
| OFF-04 | Phase 6 | Pending |
| OFF-05 | Phase 3 | Pending |
| OFF-06 | Phase 6 | Pending |
| OFF-07 | Phase 6 | Pending |
| DISP-01 | Phase 7 | Pending |
| DISP-02 | Phase 7 | Pending |
| DISP-03 | Phase 7 | Pending |
| DISP-04 | Phase 7 | Pending |
| DISP-05 | Phase 7 | Pending |
| DISP-06 | Phase 7 | Pending |
| ADMIN-01 | Phase 2 | Pending |
| ADMIN-02 | Phase 2 | Pending |
| ADMIN-03 | Phase 7 | Pending |
| ADMIN-04 | Phase 7 | Pending |
| ADMIN-05 | Phase 2 | Pending |
| ADMIN-06 | Phase 6 | Pending |
| UI-01 | Phase 1 | Pending |
| UI-02 | Phase 1 | Pending |
| UI-03 | Phase 1 | Pending |
| UI-04 | Phase 1 | Pending |
| UI-05 | Phase 3 | Pending |
| UI-06 | Phase 4 | Pending |
| UI-07 | Phase 5 | Pending |
| UI-08 | Phase 5 | Pending |
| UI-09 | Phase 3 | Pending |
| UI-10 | Phase 4 | Pending |
| UI-11 | Phase 1 | Pending |
| UI-12 | Phase 1 | Pending |
| UI-13 | Phase 1 | Pending |

**Coverage:**
- v1 requirements: 79 total
- Mapped to phases: 79
- Unmapped: 0 ✓

---
*Requirements defined: 2026-05-19*
*Last updated: 2026-05-19 after initial definition*
