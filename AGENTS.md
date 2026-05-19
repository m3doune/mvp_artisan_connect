# AGENTS — ArtisanConnect

> Marketplace de services à domicile — Dakar, Sénégal
> Phase: MVP (100% gratuit)

## Project State

This repo contains **planning artifacts only** — no Flutter app code exists yet.
Do not attempt to run `flutter build` or `flutter test`.

## Stack (decided, not implemented)

| Layer | Technology |
|---|---|
| Mobile | Flutter (dark-only, Inter font, kelly green `#00C805` accent) |
| Backend | Nhost (Postgres + Hasura GraphQL + Auth + Storage) |
| Chat/Calls | ConnectyCube (free tier) + dual-write to Nhost Postgres |
| Admin | Forest Admin (direct Postgres connection) |
| Offline | Isar (Flutter) + manual delta GraphQL sync |
| Notifications | Hasura event triggers → Nhost serverless functions → FCM |
| Geolocation | PostGIS + GPS with manual zone dropdown fallback |

## Key Files

| File | Purpose |
|---|---|
| `PRD.md` | Full product spec — schema, permissions, state machines, ADRs |
| `DESIGN.md` | Design system — colors, typography, spacing, components, screen wireframes |
| `CONTEXT.md` | Domain glossary + business rules (concise) |
| `theme.dart` | Flutter design tokens (AppColors, AppTextStyles, AppSpacing, AppTheme) |
| `migrations/001_core_schema.sql` | Complete Postgres schema with triggers and functions |
| `migrations/002_seed_data.sql` | Seed: 13 categories, skills, 20 Dakar zones, app settings |

## Business Rules an Agent Must Know

- **Dual-role:** Every user is `customer` by default; can also be `artisan` simultaneously
- **Chat/calls gated:** Only available after booking is `accepted` or open request has a candidate
- **Booking expiry:** `pending` bookings auto-cancel after 24h; open requests expire after 48h
- **Reviews:** 1 per booking, non-anonymous, artisan can reply once (300 chars), rating averaged over 12 months
- **KYC:** 3 layers (ID photo, professional card, selfie) — admin-reviewed via Forest Admin
- **Phone numbers:** Never exposed between users; collected but not verified in MVP
- **FCFA stored as integers** — no decimals in the database
- **Dark-only** — no light theme for MVP

## Booking State Machine

`pending` → `accepted` → `in_progress` → `completed` → (review)
- `pending` → `rejected` (artisan) or auto-cancelled (24h timeout)
- `accepted` → `cancelled` (either party, reason required)
- `accepted` → `no_show` (customer reports, 30min grace after scheduled time)

## Architecture Pattern

Flutter app follows **clean architecture** with Riverpod DI:
```
lib/ → core/ | data/ (datasources, models, repos) | domain/ (entities, repos, usecases) | presentation/ (screens, widgets) | services/ | di/
```

## Hasura Roles

- `user` with metadata `role: customer` — create requests, book, chat, review
- `user` with metadata `role: artisan` — manage profile, receive requests, chat, calls
- `admin` — full access, KYC review, dispute resolution

## When Implementing

- Read `PRD.md` section 2.5 for the exact Flutter project structure to create
- Use `theme.dart` tokens directly — they are the source of truth for colors/spacing/typography
- Match `migrations/001_core_schema.sql` table names and column names exactly
- FCFA amounts are `INTEGER` in Postgres, never `FLOAT` or `DECIMAL`
- All UUIDs use `gen_random_uuid()` default
- French is the default language; Wolof (`wo`) is planned for V2
