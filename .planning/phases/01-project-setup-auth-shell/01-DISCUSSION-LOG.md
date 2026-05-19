# Phase 1: Project Setup + Auth + Shell - Discussion Log

**Date:** 2026-05-19
**Mode:** Interactive (default)
**Areas discussed:** 1 of 4 presented

## Gray Areas Presented

1. State management — Riverpod confirmed?
2. Project structure — Clean architecture?
3. Auth flow — Onboarding gate?
4. FCM token — Storage strategy?

**User selected:** FCM token — Storage strategy

## Discussion: FCM Token Storage

| Question | Options | Selection | Notes |
|---|---|---|---|
| Where should the FCM token be stored? | Nhost profiles only / Local cache + Nhost / Secure storage + Nhost | Nhost profiles only (Recommended) | Per NOTF-08 — simple, single source of truth |
| Which package to use for FCM integration? | firebase_messaging package / Nhost SDK wrapper | firebase_messaging package (Recommended) | Standard Flutter approach, more control |
| When should we capture the FCM token? | After auth, before onboarding / At app startup | After auth, before onboarding | Ensures token linked to authenticated user |
| How should we handle FCM token updates? | On each login / On token refresh events | On each login (Recommended) | Simple, covers device changes |

## Decisions Captured

- FCM token stored in Nhost `profiles` table only
- Use `firebase_messaging` package directly
- Capture token after Google auth, before onboarding
- Update token on each login

## Deferred Ideas

None.

---

*Discussion completed: 2026-05-19*
