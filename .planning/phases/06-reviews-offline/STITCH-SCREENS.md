# Phase 6 — Stitch Screen Prompts

> **Stitch Project:** `projects/18396536918942162697` (ArtisanConnect)
> **Design System:** Dark mode, Inter font, `#00C805` accent, `#1A1A1A` canvas, 8px roundness
> **Device:** MOBILE

## Screens to Generate

### Screen 1: Review Creation
**Purpose:** Customer leaves a review after booking completion.

```
ArtisanConnect - Review Creation: Dark mobile app (#1A1A1A). Header "Laisser un avis". Artisan summary card: 64px circular photo, name in title, "Plombier • Almadies", booking date "15 Mai 2026". Rating section: 5 large star icons (48px each), tap to select, "Votre note" label below. Selected stars fill green (#00C805), unselected are gray (#3A3A3A). Tag selection: "Qu'est-ce qui vous a plu?" — wrapped chips: "Ponctuel", "Professionnel", "Bon prix", "Travail soigné", "Sympathique", "Rapide" — selected chips have green background tint. Comment textarea: "Ajouter un commentaire (optionnel)", 500 char limit with counter, placeholder "Décrivez votre expérience...". Photo upload: "Ajouter des photos (max 3)" — 3 square placeholders with camera icon. Bottom: Green "Publier l'avis" pill button, gray "Plus tard" button. Info text: "Votre avis sera visible publiquement avec votre nom."
```

### Screen 2: Review Display (on Artisan Profile)
**Purpose:** Shows reviews on artisan's profile with artisan reply.

```
ArtisanConnect - Review Display: Dark mobile app (#1A1A1A). Header with back arrow, "Avis (12)" title. Summary card at top: Large "4.8" in display-1 (36px), 5-star bar showing distribution (5★: 8, 4★: 3, 3★: 1, 2★: 0, 1★: 0), "Sur 12 avis — 12 derniers mois". Scrollable review list. Each review card: Customer name + small avatar (32px), star rating, date "Il y a 3 jours", tag pills ("Ponctuel", "Professionnel"), comment text in body. Optional: 2-3 photo thumbnails in a row. Artisan reply (if exists): Indented card with surface-2 background, "Réponse de Moussa" in caption, reply text in body-muted, "Il y a 2 jours". Empty state: "Aucun avis pour le moment". Pull-to-refresh supported.
```

### Screen 3: Artisan Profile with Reviews Section
**Purpose:** Full artisan profile integrating reviews, services, and booking CTA.

```
ArtisanConnect - Artisan Profile with Reviews: Dark mobile app (#1A1A1A). Top hero section: 96px circular photo centered, name in display-2, verified+ badge (green star), rating "★ 4.8 (12 avis)" in caption. Stats row: "3 ans" | "45 bookings" | "98% accepté" separated by dividers. Tab bar: "Services" (active), "Avis", "À propos". Services tab: List of services with prices in FCFA. Avis tab: Embedded review list (same as Screen 2, scrollable). À propos tab: Bio text, zone de service with map pin icon, payment methods (Cash, Wave, Orange Money icons). Sticky bottom bar: Green "Réserver" pill button + gray "Contacter" secondary button. Bottom nav bar.
```

### Screen 4: Offline Mode Indicator
**Purpose:** Shows offline state and sync status throughout the app.

```
ArtisanConnect - Offline Indicator States: Dark mobile app (#1A1A1A). Show 3 states as separate frames. State 1 (Offline banner): Top banner across full width — orange (#F5A623) background, wifi-off icon, "Mode hors ligne — Vos actions seront synchronisées à la reconnexion". State 2 (Syncing): Same banner but green (#00C805) background, sync icon spinning, "Synchronisation en cours...". State 3 (Synced): Brief toast notification at bottom — green background, checkmark icon, "Synchronisation terminée", auto-dismiss after 3 seconds. Show how cached data appears: Booking cards with "Hors ligne" tag, chat messages with "En attente d'envoi" status, search results with "Données en cache" label.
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
| Ink (text) | `#F5F5F5` |
| Ink-muted | `#AAAAAA` |
| Font | Inter |
| Radius | 8px (cards), 4px (inputs), pill (buttons/tags) |
