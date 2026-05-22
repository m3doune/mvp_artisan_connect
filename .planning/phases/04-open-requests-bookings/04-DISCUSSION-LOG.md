# Phase 04: Open Requests + Direct Bookings - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-05-22
**Phase:** 04-Open Requests + Direct Bookings
**Areas discussed:** Open Request Photos, Artisan Dashboard Request Discovery, Booking Cancellation + No-Show Flow, Booking List Filtering + Swipe Actions

---

## Open Request Photos

| Option | Description | Selected |
|--------|-------------|----------|
| Max 3 photos, same compression as KYC (800px, JPEG 80%) | Consistent with Phase 2 KYC pattern. ~200-400KB each, max ~1.2MB per request. | ✓ |
| Max 5 photos, lighter compression (1200px, JPEG 75%) | Customers may want to show more angles of a problem. Larger photos but still reasonable at ~500KB each. | |
| Max 3 photos, lighter compression (1024px, JPEG 75%) | Middle ground — enough detail to show the problem, but not as heavy as KYC identity docs. | |

**User's choice:** Max 3 photos, same compression as KYC (800px, JPEG 80%)
**Notes:** User also clarified that BOTH open requests AND direct bookings allow photos (not just open requests). Reuse Phase 2 camera/gallery picker pattern.

---

## Artisan Dashboard — Request Discovery

| Option | Description | Selected |
|--------|-------------|----------|
| All zones the artisan registered in (up to 3) | Artisan explicitly selected these zones during profile setup. More opportunities to find work. | ✓ |
| Only the artisan's current GPS zone | More relevant to where they actually are right now. But artisan might miss requests if they're traveling between zones. | |
| All registered zones + current GPS zone combined | Union of registered zones and current GPS zone. Maximum coverage without being irrelevant. | |

**User's choice:** All zones the artisan registered in (up to 3)
**Notes:** User proposed hybrid real-time approach: push notification when app is closed, real-time GraphQL subscription when app is open. This was accepted as the final design.

---

## Booking Cancellation + No-Show Flow

### Cancellation Reasons

| Option | Description | Selected |
|--------|-------------|----------|
| Predefined list: 'Urgence personnelle', 'Artisan en retard', 'Problème résolu', 'Changement de plans', 'Autre' | Structured reasons help admin/analytics. | ✓ |
| Free-text only (required, max 200 chars) | Maximum flexibility. But harder to analyze patterns. | |
| Predefined list + 'Autre' with free-text detail | Best of both worlds. | |

**User's choice:** Predefined list: 'Urgence personnelle', 'Artisan en retard', 'Problème résolu', 'Changement de plans', 'Autre'

### Cancellation UI

| Option | Description | Selected |
|--------|-------------|----------|
| Bottom sheet modal with reason selector + 'Confirmer l'annulation' button. Immediate on confirm. | Quick access without leaving booking detail. Standard pattern in ride-hailing apps. | ✓ |
| Separate 'Cancel Booking' screen with reason selector + confirmation dialog. Immediate on final confirm. | More space for explanation text. Slightly more taps. | |
| Bottom sheet modal with reason selector + confirmation dialog ('Êtes-vous sûr?'). Immediate on final confirm. | Extra safety step since cancellation is irreversible. | |

**User's choice:** Bottom sheet modal with reason selector + 'Confirmer l'annulation' button. Immediate on confirm.

### No-Show Handling

| Option | Description | Selected |
|--------|-------------|----------|
| 'Signaler un no-show' button appears on booking detail exactly 30min after scheduled time | Enforced grace period. Button is hidden before 30min, appears automatically after. | |
| Customer can manually trigger no-show anytime after scheduled time (no enforced grace) | Simpler implementation — no timer logic. But customer might flag too early. | |
| Push notification at T+30min with direct 'Signaler no-show' action | Proactive notification reminds customer. Tapping action button marks no-show immediately. | ✓ |

**User's choice:** Push notification at T+30min with direct 'Signaler no-show' action
**Notes:** Booking detail screen also shows fallback button if notification is missed.

---

## Booking List Filtering + Swipe Actions

### Swipe Actions

| Option | Description | Selected |
|--------|-------------|----------|
| Artisan dashboard only: swipe right = 'Accepter' (green), swipe left = 'Refuser' (red) on incoming bookings | Matches UI-10 description of accept/decline. Artisan needs quick actions on new bookings. | ✓ |
| Customer Activity tab only: swipe right = 'Contacter' (green), swipe left = 'Annuler' (red) on their bookings | Customer might want quick cancel or chat access from the list. | |
| Both: artisan gets accept/decline on incoming; customer gets cancel/contact on their bookings | Most comprehensive. But more complex to implement. | |

**User's choice:** Artisan dashboard only: swipe right = 'Accepter' (green), swipe left = 'Refuser' (red) on incoming bookings

### Filter Tabs

| Option | Description | Selected |
|--------|-------------|----------|
| Toutes / À venir / En cours / Terminées / Annulées | Comprehensive. 'À venir' = pending + accepted with future date. 'En cours' = in_progress. | ✓ |
| Toutes / En attente / Acceptées / Terminées | Simpler, focused on actionable states. | |
| Toutes / À venir / Passées | Minimal. 'À venir' = pending + accepted + in_progress. 'Passées' = completed + cancelled + no_show. | |

**User's choice:** Toutes / À venir / En cours / Terminées / Annulées

---

## the agent's Discretion

- GraphQL subscription deduplication strategy for artisan dashboard
- Bottom sheet modal animation and exact layout
- No-show push notification scheduling mechanism (local notification vs FCM scheduled push)
- Booking card exact layout within Activity tab list
- Exact timestamp formatting for booking list

## Deferred Ideas

- Dispute/no-show dispute flow — deferred to Phase 7
- Booking reminder notification (2h before) — deferred to Phase 5/6
- Rebooking / repeat booking — new capability for future phase
- Real-time artisan location tracking during booking — V2/out of scope

---

*Phase: 04-Open Requests + Direct Bookings*
*Discussion date: 2026-05-22*
