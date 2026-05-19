# ArtisanConnect

## What This Is

Marketplace mobile app connecting verified home-service artisans (plumbers, electricians, masons, etc.) with customers in Dakar, Senegal. Google OAuth login, KYC verification, real-time chat/calls, GPS-based matching, and a booking system with strict state machine. MVP is 100% free — monetization via credits/subscriptions in Phase 2.

## Core Value

Trust in the informal home-services market — verified artisans, transparent pricing, and community ratings so customers can book with confidence.

## Requirements

### Validated

(None yet — ship to validate)

### Active

- [ ] Google OAuth auth + onboarding (phone, name, role selection)
- [ ] Dual-role user model (customer default, artisan activation via KYC)
- [ ] KYC 3-layer submission + admin review (Forest Admin)
- [ ] Artisan search by category + zone (PostGIS + full-text, relevance scoring)
- [ ] Open request creation + artisan application flow
- [ ] Direct booking with state machine (pending → accepted → in_progress → completed)
- [ ] Chat (text + audio) gated behind accepted booking/open request
- [ ] P2P voice calls (ConnectyCube) gated behind accepted booking
- [ ] Review system (1 per booking, non-anonymous, artisan reply 1×)
- [ ] Push notifications (Hasura events → Nhost functions → FCM)
- [ ] Offline mode (Isar cache + manual delta GraphQL sync)
- [ ] Dispute reporting + admin resolution
- [ ] User blocking (unilateral, no notification)
- [ ] Admin dashboard (Forest Admin on Nhost Postgres)
- [ ] Dark-only UI with Inter font, kelly green accent (#00C805)

### Out of Scope

- Payment processing (Wave/Orange Money) — MVP is free, V2
- Wolof language (i18n) — planned V2
- Credit/subscription monetization — planned Phase 2
- Real-time GPS tracking of artisans — V2
- Auto-matching algorithm — V2
- Light theme — dark-only for MVP

## Context

**Existing artifacts:** Complete PRD (schema, permissions, state machines, ADRs), full design system (colors, typography, spacing, component specs, screen wireframes), Flutter theme.dart with design tokens, and two SQL migrations (core schema + seed data for 13 categories, 20 Dakar zones).

**Backend:** Nhost (Postgres + Hasura GraphQL + Auth + Storage) — free tier, 10k MAU.
**Chat/Calls:** ConnectyCube free tier (1k users, 30-day retention) with dual-write to Nhost Postgres.
**Admin:** Forest Admin connected directly to Nhost Postgres.
**Offline:** Isar local cache with manual delta sync.
**Notifications:** Hasura event triggers → Nhost serverless functions → FCM.

**Market:** Dakar, Senegal — 20 communes seeded, GPS coordinates included. French default language. FCFA stored as integers.

**Known risks:** ConnectyCube free tier caps at 1k users; Nhost storage 1GB limit; platform leakage (users exchanging numbers outside app); unstable network connectivity requiring robust offline mode.

## Constraints

- **Tech stack**: Flutter + Nhost + ConnectyCube + Forest Admin — decided, not negotiable for MVP
- **Budget**: $0–$87/month (free tiers only until validated)
- **Timeline**: MVP in ~3 months
- **Storage**: 1GB Nhost limit — requires aggressive client-side compression
- **Phone numbers**: Collected but NOT verified in MVP (no Twilio/SMS cost)

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Nhost as backend MVP | Free tier, Hasura GraphQL native, Google Auth built-in, no infra to manage | ✓ Good |
| Flutter for mobile | Single codebase Android+iOS, ConnectyCube + GraphQL SDKs available | ✓ Good |
| ConnectyCube + dual-write | Chat + calls in one SDK, free tier sufficient for 1k users, Nhost as permanent store | ✓ Good |
| Google Auth + phone unverified | $0 auth cost, 1-tap onboarding, >80% Google penetration in Senegal | ✓ Good |
| Forest Admin for admin | Direct Postgres connection, fast KYC/moderation workflows, free for 5 admins | ✓ Good |
| Isar + manual delta sync | Fast, lightweight, predictable with GraphQL model | ✓ Good |
| Monetization deferred | Volume acquisition first, data model pre-built for transition | ✓ Good |
| Dark-only UI | Battery savings on OLED, matches Uber/Robinhood aesthetic, less dev complexity | ✓ Good |

## Evolution

This document evolves at phase transitions and milestone boundaries.

**After each phase transition** (via `/gsd-transition`):
1. Requirements invalidated? → Move to Out of Scope with reason
2. Requirements validated? → Move to Validated with phase reference
3. New requirements emerges? → Add to Active
4. Decisions to log? → Add to Key Decisions
5. "What This Is" still accurate? → Update if drifted

**After each milestone** (via `/gsd-complete-milestone`):
1. Full review of all sections
2. Core Value check — still the right priority?
3. Audit Out of Scope — reasons still valid?
4. Update Context with current state

---
*Last updated: 2026-05-19 after initialization*
