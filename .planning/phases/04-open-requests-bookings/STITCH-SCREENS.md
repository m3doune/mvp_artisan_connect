# Phase 4 — Stitch Screen Prompts

> **Stitch Project:** `projects/18396536918942162697` (ArtisanConnect)
> **Design System:** Dark mode, Inter font, `#00C805` accent, `#1A1A1A` canvas, 8px roundness
> **Device:** MOBILE

## Screens to Generate

### Screen 1: Open Request Creation
**Purpose:** Customer posts an open request for artisans to apply to.

```
ArtisanConnect - Open Request Creation: Dark mobile app (#1A1A1A). Header "Nouvelle demande". Form: Category selector (dropdown with icon, e.g., "🔧 Plombier"), Description textarea (placeholder "Décrivez le problème en détail...", 500 char limit, shows counter), Urgency selector (3 chips: Normal, Urgent [orange tint], Très urgent [red tint]), Zone selector (auto-detected "Almadies" with manual dropdown fallback), Date/Time picker (optional, "Planifier pour plus tard"). Photo attachment button (camera icon, "Ajouter des photos"). Bottom: Green "Publier la demande" pill button, gray "Annuler" button. Info banner at top: "Les artisans de votre zone recevront une notification et pourront postuler."
```

### Screen 2: Open Request Detail (Customer View)
**Purpose:** Customer sees their posted request and incoming applications.

```
ArtisanConnect - Open Request Detail: Dark mobile app (#1A1A1A). Header with back arrow, "Demande: Fuite d'eau" title. Request card: Category icon + name, description text, urgency pill (orange "URGENT"), zone, posted time "Il y a 5 min", photo thumbnails if attached. Section "Candidatures (3)" — list of applicant cards. Each card: 48px circular photo, artisan name + rating, verified badge, "3 ans d'expérience", "★ 4.8 (12 avis)", green "Accepter" button + gray "Refuser" button side by side. Accepted applicant highlighted with green border. Bottom: Gray "Fermer la demande" button (disables after accepting).
```

### Screen 3: Booking Creation (Direct Booking)
**Purpose:** Customer books an artisan directly with date/time and description.

```
ArtisanConnect - Booking Creation: Dark mobile app (#1A1A1A). Header "Réserver Moussa Diallo". Artisan summary card at top: 48px photo, name, rating, verified badge, "Plombier • Almadies", "Déplacement dès 2 000 FCFA". Form: Date picker (calendar view, selectable dates highlighted), Time picker (hour:minute dropdowns), Description textarea (placeholder "Décrivez ce que vous besoin...", 300 char limit), Address field (auto-filled with user's zone, editable). Summary box: "Récapitulatif" — Date, Time, Zone, Frais de déplacement: 2 000 FCFA. Bottom: Green "Confirmer la réservation" pill button. Info text: "L'artisan aura 24h pour accepter votre demande."
```

### Screen 4: Booking Detail
**Purpose:** Shows booking status, details, and action buttons based on state.

```
ArtisanConnect - Booking Detail: Dark mobile app (#1A1A1A). Header: Back arrow, "Réservation" title. Status pill at top: "En attente" (orange), "Accepté" (green), "En cours" (blue), "Terminé" (gray), or "Annulé" (red). Booking card: Date/time in display format, artisan name + photo, service description, address with location icon, total cost in FCFA. Action buttons based on state: If pending — gray "Annuler" button. If accepted — green "Contacter" button + gray "Annuler" button. If in_progress — green "Marquer comme terminé" button. If completed — green "Laisser un avis" button. Timeline section: "Historique" — timestamped events (Created, Sent, Accepted, In Progress, Completed) with checkmarks. Bottom: "Besoin d'aide?" link for disputes.
```

### Screen 5: Booking List (Activity Tab)
**Purpose:** Shows all bookings with status filtering and swipe actions.

```
ArtisanConnect - Booking List (Activity): Dark mobile app (#1A1A1A). Header "Activité". Filter tabs at top: "Toutes" (active, green underline), "À venir", "En cours", "Terminées", "Annulées". Scrollable list of booking cards. Each card: Date/time header in caption, status pill (colored), artisan name + photo, service description in body, address in caption with icon, action button based on state. Swipe left: "Annuler" (red background). Swipe right: "Contacter" (green background). Empty state when no bookings: Illustration icon, "Aucune réservation", "Vos réservations apparaîtront ici", green "Trouver un artisan" button. Pull-to-refresh supported.
```

### Screen 6: Artisan Dashboard (Incoming Requests)
**Purpose:** Artisan sees incoming open requests and can apply.

```
ArtisanConnect - Artisan Dashboard: Dark mobile app (#1A1A1A). Top bar: Online toggle switch (green "EN LIGNE" / gray "HORS LIGNE") left, notification bell right. Section "Demandes entrantes (3)" — list of request cards. Each card: Category icon + name, zone, urgency pill, time "Il y a 5 min", description preview (2 lines), green "Accepter" + gray "Refuser" buttons. Section "Aujourd'hui" — timeline of confirmed bookings: "09:00 Installation compteur — Amadou Ba • Plateau", "14:00 Réparation prise — Fatou Sow • Almadies". Section "Cette semaine" — summary: "3 bookings confirmés", "★ 4.8 (12 avis)". Bottom nav bar.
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
| Info | `#3B82F6` |
| Ink (text) | `#F5F5F5` |
| Ink-muted | `#AAAAAA` |
| Font | Inter |
| Radius | 8px (cards), 4px (inputs), pill (buttons/tags) |
