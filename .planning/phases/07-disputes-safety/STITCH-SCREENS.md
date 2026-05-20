# Phase 7 — Stitch Screen Prompts

> **Stitch Project:** `projects/18396536918942162697` (ArtisanConnect)
> **Design System:** Dark mode, Inter font, `#00C805` accent, `#1A1A1A` canvas, 8px roundness
> **Device:** MOBILE

## Screens to Generate

### Screen 1: Dispute Report Creation
**Purpose:** User files a dispute report linked to a booking.

```
ArtisanConnect - Dispute Report: Dark mobile app (#1A1A1A). Header "Signaler un problème". Booking context card at top: Booking ID, artisan name + photo, date, service description — read-only with lock icon. Reason selector: Dropdown with predefined reasons — "Service non rendu", "Qualité insuffisante", "Comportement inapproprié", "Arnaque", "Autre". Description textarea: "Décrivez le problème en détail...", 1000 char limit with counter. Evidence photos: "Ajouter des preuves (max 5)" — 5 square placeholders with camera icon, uploaded photos show thumbnails with remove (X). Urgency indicator: Auto-set based on reason — "Arnaque" shows red warning banner. Bottom: Red "Envoyer le signalement" pill button, gray "Annuler" button. Info text: "Un administrateur examinera votre signalement sous 24-48h."
```

### Screen 2: Dispute Detail (User View)
**Purpose:** User tracks their dispute status and sees admin resolution.

```
ArtisanConnect - Dispute Detail: Dark mobile app (#1A1A1A). Header with back arrow, "Signalement #DIS-0042". Status pill at top: "En cours d'examen" (orange), "Résolu — Sanction" (green), or "Rejeté — Non fondé" (gray). Timeline section: "Historique" — timestamped events: "Signalement créé — 15 Mai 14:30", "Pris en charge par Admin Amina — 15 Mai 16:00", "Résolu — 16 Mai 10:00". Original report: Read-only card showing reason, description, photo thumbnails. Admin resolution card (if resolved): Surface-1 background, "Décision de l'administrateur" in headline, resolution text in body, action taken "Sanction: Avertissement envoyé à l'artisan". If dismissed: "Motif: Insuffisance de preuves — Veuillez contacter le support pour plus d'informations." Bottom: "Contacter le support" link.
```

### Screen 3: Block User Confirmation
**Purpose:** User confirms blocking another user with reason selection.

```
ArtisanConnect - Block User Confirmation: Dark mobile app (#1A1A1A). Modal/bottom sheet style. Header: Warning icon (orange triangle), "Bloquer cet utilisateur?" in headline. User card: 64px circular photo, name in title, "Plombier • Almadies". Reason selector: "Pourquoi souhaitez-vous bloquer cet utilisateur?" — Radio button list: "Comportement inapproprié", "Harcèlement", "Arnaque", "Autre raison". If "Autre" selected: Textarea appears "Précisez la raison..." (200 char limit). Warning box: Orange-tinted card with "⚠️ Cette action est irréversible. Cet utilisateur ne pourra plus: Voir votre profil, Vous envoyer des messages, Répondre à vos demandes, Vous appeler." Bottom: Red "Bloquer" pill button, gray "Annuler" button.
```

### Screen 4: Blocked Users List
**Purpose:** User manages their blocked users list.

```
ArtisanConnect - Blocked Users List: Dark mobile app (#1A1A1A). Header with back arrow, "Utilisateurs bloqués" title. Info banner at top: "Les utilisateurs bloqués ne peuvent plus interagir avec vous. Vous ne verrez plus leur profil ni leurs messages." Scrollable list of blocked users. Each item: 48px circular avatar (grayscale), name in title, "Bloqué le 10 Mai 2026" in caption-muted, green "Débloquer" button right-aligned. Empty state: Shield illustration, "Aucun utilisateur bloqué", "Les utilisateurs que vous bloquez apparaîtront ici". Search bar to find specific blocked user. Bottom: "Besoin d'aide?" link to support.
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
