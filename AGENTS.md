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

## Stitch — UI Screen Generation

**Project:** `projects/18396536918942162697` (ArtisanConnect)

Each phase that creates screens has a `STITCH-SCREENS.md` file in its phase directory with ready-to-use prompts.

### Workflow (before implementing any screen in Flutter)

1. **Read the phase's `STITCH-SCREENS.md`** — `.planning/phases/NN-{phase-name}/STITCH-SCREENS.md`
2. **Generate each screen** via Stitch MCP:
   ```
   stitch_generate_screen_from_text(
     projectId="18396536918942162697",
     prompt="<prompt from STITCH-SCREENS.md>",
     deviceType="MOBILE"
   )
   ```
3. **Handle timeouts:** Stitch generation can take several minutes and may return a timeout error even though processing continues. If a timeout occurs:
   - **Do NOT retry** the generation call
   - Poll with `stitch_list_screens(projectId="18396536918942162697")` every 30 seconds (up to 10 attempts)
   - Once the screen appears in the list, retrieve it with `stitch_get_screen` to verify it rendered correctly
   - Only proceed to the next screen or to Flutter implementation after confirming the screen is ready
4. **Review generated screens** in Stitch UI — iterate with variants if needed
5. **Use approved designs** as visual reference when writing Flutter widgets
6. **Match DESIGN.md tokens exactly** — colors, spacing, typography, radius

### Phase Screen Inventory

| Phase | Screens | File |
|-------|---------|------|
| 1 | ✅ Built in Flutter (8 screens) | N/A |
| 2 | 3 (Profile Edit, KYC Submission, KYC Status) | `02-artisan-profile-kyc/STITCH-SCREENS.md` |
| 3 | 3 (Home, Search Results, Artisan Detail) | `03-search-discovery/STITCH-SCREENS.md` |
| 4 | 6 (Open Request ×2, Booking ×2, Booking List, Artisan Dashboard) | `04-open-requests-bookings/STITCH-SCREENS.md` |
| 5 | 4 (Chat List, Chat Screen, Voice Call, Online Dashboard) | `05-chat-calls/STITCH-SCREENS.md` |
| 6 | 4 (Review Creation, Review Display, Profile with Reviews, Offline Indicator) | `06-reviews-offline/STITCH-SCREENS.md` |
| 7 | 4 (Dispute Report, Dispute Detail, Block Confirmation, Blocked List) | `07-disputes-safety/STITCH-SCREENS.md` |

**Total: 24 screen prompts** across 6 phases.

### Rules

- **MUST generate Stitch screens before writing Flutter UI code** for any new screen
- **MUST use the exact prompts** in `STITCH-SCREENS.md` — they encode DESIGN.md tokens
- **MUST review generated screens** in Stitch UI before implementation
- **NEVER skip Stitch** and write Flutter UI from memory or imagination
- **NEVER deviate from DESIGN.md tokens** — use `theme.dart` as source of truth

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

- **FIRST:** Read the phase's `STITCH-SCREENS.md` and generate screens via Stitch MCP (see Stitch section above)
- Read `PRD.md` section 2.5 for the exact Flutter project structure to create
- Use `theme.dart` tokens directly — they are the source of truth for colors/spacing/typography
- Match `migrations/001_core_schema.sql` table names and column names exactly
- FCFA amounts are `INTEGER` in Postgres, never `FLOAT` or `DECIMAL`
- All UUIDs use `gen_random_uuid()` default
- French is the default language; Wolof (`wo`) is planned for V2

<!-- gitnexus:start -->
# GitNexus — Code Intelligence

This project is indexed by GitNexus as **mvp_artisan_connect** (674 symbols, 1140 relationships, 3 execution flows). Use the GitNexus MCP tools to understand code, assess impact, and navigate safely.

> If any GitNexus tool warns the index is stale, run `npx gitnexus analyze` in terminal first.

## Always Do

- **MUST run impact analysis before editing any symbol.** Before modifying a function, class, or method, run `gitnexus_impact({target: "symbolName", direction: "upstream"})` and report the blast radius (direct callers, affected processes, risk level) to the user.
- **MUST run `gitnexus_detect_changes()` before committing** to verify your changes only affect expected symbols and execution flows.
- **MUST warn the user** if impact analysis returns HIGH or CRITICAL risk before proceeding with edits.
- When exploring unfamiliar code, use `gitnexus_query({query: "concept"})` to find execution flows instead of grepping. It returns process-grouped results ranked by relevance.
- When you need full context on a specific symbol — callers, callees, which execution flows it participates in — use `gitnexus_context({name: "symbolName"})`.

## Never Do

- NEVER edit a function, class, or method without first running `gitnexus_impact` on it.
- NEVER ignore HIGH or CRITICAL risk warnings from impact analysis.
- NEVER rename symbols with find-and-replace — use `gitnexus_rename` which understands the call graph.
- NEVER commit changes without running `gitnexus_detect_changes()` to check affected scope.

## Resources

| Resource | Use for |
|----------|---------|
| `gitnexus://repo/mvp_artisan_connect/context` | Codebase overview, check index freshness |
| `gitnexus://repo/mvp_artisan_connect/clusters` | All functional areas |
| `gitnexus://repo/mvp_artisan_connect/processes` | All execution flows |
| `gitnexus://repo/mvp_artisan_connect/process/{name}` | Step-by-step execution trace |

## CLI

| Task | Read this skill file |
|------|---------------------|
| Understand architecture / "How does X work?" | `.claude/skills/gitnexus/gitnexus-exploring/SKILL.md` |
| Blast radius / "What breaks if I change X?" | `.claude/skills/gitnexus/gitnexus-impact-analysis/SKILL.md` |
| Trace bugs / "Why is X failing?" | `.claude/skills/gitnexus/gitnexus-debugging/SKILL.md` |
| Rename / extract / split / refactor | `.claude/skills/gitnexus/gitnexus-refactoring/SKILL.md` |
| Tools, resources, schema reference | `.claude/skills/gitnexus/gitnexus-guide/SKILL.md` |
| Index, status, clean, wiki CLI commands | `.claude/skills/gitnexus/gitnexus-cli/SKILL.md` |

<!-- gitnexus:end -->
