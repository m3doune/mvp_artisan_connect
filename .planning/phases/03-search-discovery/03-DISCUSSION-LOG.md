# Phase 03: Search & Discovery - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-05-20
**Phase:** 03-Search & Discovery
**Areas discussed:** Populaires section, Zone detection, Pagination & caching, Artisan detail flow

---

## Home Screen — 'Populaires' Section

| Option | Description | Selected |
|--------|-------------|----------|
| Verified artisans only, sorted by rating | Show only KYC-verified artisans, sorted by rating. Builds trust signal for new users. | ✓ |
| Any artisan with reviews, sorted by rating | Include all artisans with at least 1 review, sorted by relevance score. More inclusive for early growth. | |
| Proximity-based (nearest artisans) | Show artisans closest to user's GPS zone, regardless of rating. Proximity-first approach. | |

**User's choice:** Verified + Proximity based, sorted by rating
**Notes:** User combined verified filter with proximity — wants both trust signal AND geographic relevance.

| Option | Description | Selected |
|--------|-------------|----------|
| 3 artisans | Matches the Stitch screen spec. Enough to show variety without overwhelming the home screen. | ✓ |
| 5 artisans | More options to browse, but requires scrolling past the section. | |
| Horizontal scroll (unlimited) | Show a horizontal scrollable row so users can swipe through more without taking vertical space. | |

**User's choice:** 3 artisans
**Notes:** Confirmed Stitch screen spec of 3 cards.

---

## Zone Detection Strategy

| Option | Description | Selected |
|--------|-------------|----------|
| Ask on first zone-dependent action | Ask only when user first interacts with zone-dependent features (search, home). Less intrusive, but may confuse users who see wrong zone initially. | ✓ |
| Ask during onboarding flow | Request GPS permission immediately after onboarding. Zone is set from day one, but may feel invasive. | |
| Default to a major zone, ask later | Default to user's most populous zone (e.g., 'Dakar' commune) or let them pick from dropdown on first home visit. | |

**User's choice:** Ask on first zone-dependent action
**Notes:** Less intrusive approach — permission requested contextually.

| Option | Description | Selected |
|--------|-------------|----------|
| Yes, persist last-selected zone | User picks a zone once, it persists across sessions. GPS can update it if they move. Simple and predictable. | |
| No, always use current GPS | Always re-check GPS on app launch. Zone updates automatically but may change unexpectedly if user travels. | ✓ |

**User's choice:** No, always use current GPS
**Notes:** Zone should reflect real-time location, not historical preference.

---

## Search Results Pagination & Caching

| Option | Description | Selected |
|--------|-------------|----------|
| Explicit 'Charger plus' button | Standard pattern, explicit user control. Easier to implement and matches SRCH-07 (20 per page). | ✓ |
| Infinite scroll (auto-load) | Smoother UX, auto-loads next page when user scrolls to bottom. Requires more state management. | |

**User's choice:** Explicit 'Charger plus' button
**Notes:** Simpler implementation, explicit user control.

| Option | Description | Selected |
|--------|-------------|----------|
| Show stale data + refresh indicator | Show cached results immediately with a subtle 'last updated X min ago' indicator. Pull-to-refresh updates. Best perceived performance. | ✓ |
| Show loading skeleton, fallback to cache | Show loading skeleton while fetching fresh data. Falls back to cache only if network fails. Always fresh but slower. | |

**User's choice:** Show stale data + refresh indicator
**Notes:** Prioritize perceived performance — show data immediately, refresh in background.

---

## Artisan Detail → Booking Flow

| Option | Description | Selected |
|--------|-------------|----------|
| Hidden (not shown at all) | Hidden until booking is accepted. No confusion about why it doesn't work. Cleanest UX. | ✓ |
| Disabled with explanatory tooltip | Visible but grayed out with tooltip 'Disponible après acceptation d'un booking'. Users know the feature exists. | |
| Shows gate message on tap | Shows a bottom sheet explaining the gating rule when tapped. More discoverable than hidden. | |

**User's choice:** Hidden (not shown at all)
**Notes:** "Contacter" is a Phase 5 feature — no placeholder needed in Phase 3.

| Option | Description | Selected |
|--------|-------------|----------|
| Direct to booking form | Tapping 'Réserver' navigates directly to the Phase 4 booking form (date/time, description). Fastest path to conversion. | ✓ |
| Confirmation step first | Shows a confirmation summary (artisan info, fee) before proceeding. Reduces accidental bookings but adds a step. | |

**User's choice:** Direct to booking form
**Notes:** Minimize friction — go straight to booking.

---

## Agent's Discretion

- Filter chip visual design (active/inactive states, icon usage)
- Category grid icon selection (emoji vs custom icons)
- Artisan card layout details within the list
- GraphQL query structure for search (single query with filters vs separate queries)
- Empty state illustrations for no-results scenarios

## Deferred Ideas

None — discussion stayed within phase scope.
