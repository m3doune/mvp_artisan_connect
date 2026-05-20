# Phase 3 — Stitch Screen Prompts

> **Stitch Project:** `projects/18396536918942162697` (ArtisanConnect)
> **Design System:** Dark mode, Inter font, `#00C805` accent, `#1A1A1A` canvas, 8px roundness
> **Device:** MOBILE

## Screens to Generate

### Screen 1: Home Screen (Category Grid + Search)
**Purpose:** Customer lands on home — search bar, category grid, popular artisans nearby.

```
ArtisanConnect - Home Screen: Dark mobile app (#1A1A1A). Top bar: User avatar (32px circle) left, "Bonjour, Amadou" in title (17px, white), notification bell icon right. Below: Search bar with magnifying glass icon, placeholder "Plombier, électricien...", 48px height, #2E2E2E background. Section header "Catégories" in headline (22px, white). 3x4 grid of category icons: circular 56px icons with emoji/symbol inside, label below in caption (13px). Categories: Plombier (wrench), Électricien (bolt), Maçon (bricks), Menuisier (saw), Peintre (brush), Jardinier (leaf), Ménage (broom), Déménagement (truck), Climatisation (snowflake), Serrurier (key), Piscine (water drop), Autre (plus). Section "Populaires près de vous" with 3 compact artisan cards stacked vertically. Each card: 48px circular photo, name + rating, verified badge, category + zone, displacement fee, green "Réserver" button. Bottom: "Voir tous →" in green text. Bottom nav bar: 4 icons (home active green, activity gray, messages gray, profile gray).
```

### Screen 2: Search Results (Filtered Artisan List)
**Purpose:** Shows artisans filtered by category + zone with sorting/filtering options.

```
ArtisanConnect - Search Results Screen: Dark mobile app (#1A1A1A). Top bar: Back arrow left, "Plombiers à Almadies" title, map/list toggle icon right. Below: Search bar with current query and clear (X) button. Filter row: Horizontal chips — "Note ⭐ 4.0+", "Prix 💰", "Vérifié 🔵", "Disponible 🟢" — active chip has green background tint. "12 résultats" in caption. Scrollable list of artisan cards (same compact format as home). Each card: 48px circular photo with border, name + star rating, verified badge (blue info color), category • zone, "Déplacement dès X FCFA", green "Réserver" button. Pull-to-refresh supported. Bottom nav bar.
```

### Screen 3: Artisan Detail Profile
**Purpose:** Full artisan profile with photo, bio, ratings, services, reviews, and booking CTA.

```
ArtisanConnect - Artisan Detail Profile: Dark mobile app (#1A1A1A). Top: Large circular photo (96px) centered, name in display-2 (28px) below, verified+ badge (green star) next to name. Rating: "★ 4.8 (12 avis)" in caption. Stats row: "3 ans d'expérience" | "45 bookings" | "98% accepté" — separated by vertical dividers. Section "À propos": Bio text in body (15px). Section "Services": List of services with prices in FCFA (e.g., "Réparation fuite — 5 000 FCFA", "Installation compteur — 15 000 FCFA"). Section "Zone de service": "Almadies, Fann, Mermoz" with location icon. Section "Avis récents": 2 review cards — customer name, star rating, comment text, tag pills (e.g., "Ponctuel", "Professionnel"). Artisan reply shown below in muted text. Sticky bottom bar: Green "Réserver" pill button (48px height) + gray "Contacter" secondary button. Bottom nav bar.
```

## Usage

Run these prompts through Stitch MCP:
```
stitch_generate_screen_from_text(
  projectId="18396536918942162697",
  prompt="<prompt text above>",
  deviceType="MOBILE"
)
```

## Design Tokens Reference

| Token | Value |
|-------|-------|
| Canvas | `#1A1A1A` |
| Surface-1 (cards) | `#242424` |
| Surface-2 (inputs) | `#2E2E2E` |
| Border | `#3A3A3A` |
| Primary | `#00C805` |
| Danger | `#FF5000` |
| Warning | `#F5A623` |
| Info (verified) | `#3B82F6` |
| Ink (text) | `#F5F5F5` |
| Ink-muted | `#AAAAAA` |
| Font | Inter |
| Radius | 8px (cards), 4px (inputs), pill (buttons/tags) |
