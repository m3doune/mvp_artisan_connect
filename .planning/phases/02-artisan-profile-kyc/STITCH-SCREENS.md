# Phase 2 — Stitch Screen Prompts

> **Stitch Project:** `projects/18396536918942162697` (ArtisanConnect)
> **Design System:** Dark mode, Inter font, `#00C805` accent, `#1A1A1A` canvas, 8px roundness
> **Device:** MOBILE

## Screens to Generate

### Screen 1: Artisan Profile Edit
**Purpose:** Customer activates artisan role by filling profile details.

```
ArtisanConnect - Artisan Profile Edit Screen: Dark mobile app (#1A1A1A background). Top header "Devenir Artisan". Form fields stacked vertically: Photo de profil (circular 80px upload placeholder with camera icon), Bio (textarea, 200 char limit, placeholder "Décrivez votre expérience..."), Années d'expérience (number input with +/- stepper), Catégories sélectionnées (wrapped chips with green active state), Zone de service (dropdown showing "Almadies, Dakar"), Frais de déplacement (text input with "FCFA" suffix), Moyens de paiement (checkbox list: Cash, Wave, Orange Money). Primary green (#00C805) pill button "Enregistrer" pinned at bottom. Inter font, Robinhood-style dense layout, 16px screen padding.
```

### Screen 2: KYC Document Submission (3-step)
**Purpose:** Artisan uploads 3 required KYC photos + optional diplomas.

```
ArtisanConnect - KYC Submission Screen: Dark mobile app (#1A1A1A). Header "Vérification d'identité". Step indicator at top: 3 circles connected by lines — Step 1 (ID Photo) active green, Step 2 (Carte Pro) gray, Step 3 (Selfie) gray. Main area: Large upload area with dashed border (#3A3A3A), camera icon, text "Photo de la pièce d'identité". Below: "Conseils: Bonne lumière, tous les coins visibles". Secondary upload area for "Diplômes (optionnel)". Bottom: Green "Continuer" button (disabled until photo uploaded), gray "Annuler" button. Inter font, 16px padding.
```

### Screen 3: KYC Status Display
**Purpose:** Shows KYC review status (pending/approved/rejected).

```
ArtisanConnect - KYC Status Screen: Dark mobile app (#1A1A1A). Center: Large status icon — orange clock for pending, green checkmark for approved, red X for rejected. Below icon: Status title "En cours de vérification" (orange #F5A623) or "Vérifié" (green #00C805) or "Rejeté" (red #FF5000). Description text: "Votre dossier est en cours d'examen par notre équipe. Délai: 24-48h." For rejected: Red-bordered card with rejection reason "Motif: Photo floue — veuillez soumettre une photo plus claire". Green "Soumettre à nouveau" button for rejected state. Inter font, centered layout, 20px vertical padding.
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
