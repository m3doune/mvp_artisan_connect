# DESIGN.md — ArtisanConnect

> **Version :** 1.0
> **Date :** 2026-05-18
> **Inspiré de :** Robinhood (consumer fintech dark mobile-first)
> **Stack cible :** Flutter

---

## 1. Visual Theme & Atmosphere

ArtisanConnect est une marketplace de services de confiance à Dakar. Le design est **dark, mobile-first, et fonctionnel** — inspiré de Robinhood et Uber. Le canvas sombre (`#1A1A1A`) fait ressortir les informations critiques, et le vert kelly (`#00C805`) porte l'émotion positive : disponibilité, confirmation, succès. Le binaire vert/rouge est le vocabulaire sémantique principal. L'interface est dense mais lisible, optimisée pour le pouce, avec une typographie géométrique serrée (Inter) qui communique la précision et la confiance.

**Principe clé :** L'utilisateur a un besoin immédiat. Chaque écran doit permettre l'action en moins de 3 secondes.

---

## 2. Color System

### 2.1 Palette principale

| Token | Valeur | Usage |
|---|---|---|
| `canvas` | `#1A1A1A` | Fond principal de l'app |
| `surface-1` | `#242424` | Cards, bottom sheets |
| `surface-2` | `#2E2E2E` | Inputs, éléments surélevés |
| `border` | `#3A3A3A` | Séparateurs, bordures |
| `ink` | `#F5F5F5` | Texte primaire |
| `ink-muted` | `#AAAAAA` | Texte secondaire, métadonnées |
| `ink-disabled` | `#666666` | Texte désactivé |

### 2.2 Accents sémantiques

| Token | Valeur | Usage |
|---|---|---|
| `primary` | `#00C805` | CTA principal, confirmations, disponibilité |
| `on-primary` | `#000000` | Texte sur fond primary |
| `primary-hover` | `#00B504` | Hover/pressed sur primary |
| `primary-10` | `rgba(0,200,5,0.1)` | Fond subtil (badges, tags actifs) |
| `primary-20` | `rgba(0,200,5,0.2)` | Fond tags sélectionnés |
| `danger` | `#FF5000` | Erreurs, annulations, urgences |
| `danger-10` | `rgba(255,80,0,0.1)` | Fond alertes douces |
| `warning` | `#F5A623` | Avertissements, statut pending |
| `info` | `#3B82F6` | Informations, badges vérifié |
| `neutral` | `#AAAAAA` | Inchangé, marché fermé, secondary |

### 2.3 Statuts

| Statut | Couleur | Contexte |
|---|---|---|
| `success` | `#00C805` | Booking accepté, KYC approuvé, paiement réussi |
| `error` | `#FF5000` | Échec, rejet, annulation |
| `pending` | `#F5A623` | En attente de validation, en cours |
| `offline` | `#666666` | Artisan hors ligne, pas de connexion |

### 2.4 Contraste & Accessibilité

| Combinaison | Ratio | WCAG |
|---|---|---|
| `#00C805` sur `#1A1A1A` | 7.7:1 | AAA |
| `#F5F5F5` sur `#1A1A1A` | 16.0:1 | AAA |
| `#AAAAAA` sur `#1A1A1A` | 7.5:1 | AAA |
| `#FF5000` sur `#1A1A1A` | 5.8:1 | AA |
| `#000000` sur `#00C805` | 11.2:1 | AAA |

**Règle :** Toutes les combinaisons texte/fond passent AA minimum. Le vert primary passe AAA.

---

## 3. Typography

### 3.1 Famille

**Inter** (Google Fonts) — open source, excellente lisibilité mobile, utilisé par Robinhood comme fallback.

### 3.2 Scale

| Style | Taille | Weight | Line-height | Letter-spacing | Usage |
|---|---|---|---|---|---|
| `display-1` | 36px | 700 | 1.0 | -0.02em | Valeurs hero (note, prix) |
| `display-2` | 28px | 700 | 1.1 | -0.02em | Titres de screen |
| `headline` | 22px | 600 | 1.2 | -0.01em | Sous-titres, sections |
| `title` | 17px | 600 | 1.3 | 0 | Titres de cartes, noms |
| `body` | 15px | 400 | 1.5 | 0 | Texte courant |
| `body-strong` | 15px | 500 | 1.5 | 0 | Labels importants |
| `caption` | 13px | 500 | 1.4 | 0 | Métadonnées, timestamps |
| `caption-sm` | 11px | 500 | 1.3 | 0.02em | Tags, badges (uppercase) |

### 3.3 Règles

- **Jamais** de letter-spacing négatif sur du body ou caption (réduit la lisibilité)
- Les **nombres** (prix, notes) utilisent `display-1` ou `display-2` pour l'impact
- Les **tags** sont toujours en `caption-sm` uppercase avec `0.02em` letter-spacing
- Le **body** ne descend jamais en dessous de 15px

---

## 4. Spacing

### 4.1 Scale

Base : **8px**

| Token | Valeur | Usage |
|---|---|---|
| `xxs` | 4px | Espacement interne très serré (icônes + texte) |
| `xs` | 8px | Padding minimal, gap entre éléments liés |
| `sm` | 12px | Padding de cartes, gap entre sections |
| `md` | 16px | Padding de screen, gap standard |
| `lg` | 24px | Espacement entre sections majeures |
| `xl` | 32px | Espacement entre blocs de contenu |
| `xxl` | 48px | Marges de section hero |
| `xxxl` | 64px | Espacement hero entre sections |

### 4.2 Règles

- Padding horizontal de screen : **16px**
- Padding vertical de screen : **20px**
- Gap entre cartes : **12px**
- Hauteur minimum des touch targets : **44×44px**

---

## 5. Radius

| Token | Valeur | Usage |
|---|---|---|
| `sm` | 4px | Inputs, petits éléments |
| `md` | 8px | Cards, boutons standard |
| `lg` | 16px | Bottom sheets, grandes cartes |
| `xl` | 24px | Modales |
| `pill` | 9999px | Tags, badges, boutons CTA, avatars |

---

## 6. Shadows

| Token | Valeur | Usage |
|---|---|---|
| `card` | `0 2px 8px rgba(0,0,0,0.3)` | Cards de résultats |
| `elevated` | `0 8px 24px rgba(0,0,0,0.4)` | Bottom sheets, modales |
| `dropdown` | `0 4px 16px rgba(0,0,0,0.35)` | Menus, dropdowns |

---

## 7. Motion

| Token | Valeur | Usage |
|---|---|---|
| `fast` | 100ms | Micro-interactions (hover, toggle) |
| `base` | 200ms | Transitions standard (navigation, apparition) |
| `slow` | 350ms | Animations complexes (bottom sheet slide) |
| `easing` | `cubic-bezier(0.4, 0, 0.2, 1)` | Courbe standard (Material) |
| `easing-spring` | `cubic-bezier(0.16, 1, 0.3, 1)` | Animations avec rebond (confirmation) |

### 7.1 Animations signatures

| Animation | Context | Durée | Easing |
|---|---|---|---|
| Bottom sheet slide up | Réservation, détails | 350ms | spring |
| Card fade-in | Résultats de recherche | 200ms | standard |
| Checkmark scale | Confirmation booking | 300ms | spring |
| Waveform pulse | Lecture message vocal | 100ms | fast |
| Toggle switch | EN LIGNE/HORS LIGNE | 150ms | fast |

### 7.2 Reduced motion

Respecter `MediaQuery.accessibleNavigation` — désactiver les animations complexes, garder les transitions fonctionnelles.

---

## 8. Components

### 8.1 Buttons

| Type | Style | Usage |
|---|---|---|
| **Primary** | Fond `#00C805`, texte `#000000`, pill, height 48px, padding horizontal 24px | CTA principal (Réserver, Confirmer, Accepter) |
| **Secondary** | Bordure `#3A3A3A`, fond transparent, texte `#F5F5F5`, pill, height 48px | Actions secondaires (Annuler, Refuser) |
| **Tertiary** | Texte seul `#00C805`, pas de fond | Liens, "Voir plus" |
| **Danger** | Fond `#FF5000`, texte `#FFFFFF`, pill, height 48px | Supprimer, Signaler, Bloquer |
| **Icon** | Cercle 44px, fond `#2E2E2E`, icône `#F5F5F5` | Actions flottantes (micro, photo, appel) |

### 8.2 Cards

**Artisan Card (compacte) :**
```
┌──────────────────────────────────────┐
│ [48px]  Moussa Diallo          ⭐ 4.8│
│  round  🔵 Vérifié+                  │
│         Plombier • Almadies          │
│         Déplacement dès 2 000 FCFA   │
│                              [Réserver]│
└──────────────────────────────────────┘
```
- Fond: `#242424`, radius `md` (8px), padding `sm` (12px)
- Séparateur: `1px` solid `#3A3A3A` en bas (sauf dernière carte)
- Photo: circulaire 48px, bordure `2px` solid `#3A3A3A`

**Booking Card :**
- Fond: `#242424`, radius `md`, padding `md` (16px)
- Header: date/heure en `caption`, statut en pill coloré
- Body: description en `body`, adresse en `caption` + icône
- Footer: nom de l'artisan + bouton d'action

### 8.3 Tags / Pills

| Type | Style |
|---|---|
| **Verified** | Fond `rgba(59,130,246,0.15)`, texte `#3B82F6`, icône ✓, radius `pill`, height 20px |
| **Verified+** | Fond `rgba(0,200,5,0.15)`, texte `#00C805`, icône ★, radius `pill`, height 20px |
| **Status (pending)** | Fond `rgba(245,166,35,0.15)`, texte `#F5A623` |
| **Status (active)** | Fond `rgba(0,200,5,0.15)`, texte `#00C805` |
| **Status (error)** | Fond `rgba(255,80,0,0.15)`, texte `#FF5000` |
| **Review tag** | Fond `#2E2E24`, texte `#F5F5F5`, radius `pill`, height 24px |

### 8.4 Inputs

- Fond: `#2E2E2E`
- Bordure: `1px` solid `#3A3A3A` (focus: `#00C805`)
- Radius: `sm` (4px)
- Height: `48px`
- Padding horizontal: `16px`
- Label: `caption` au-dessus, `ink-muted`
- Placeholder: `#666666`

### 8.5 Bottom Sheets

- Fond: `#242424`
- Radius top: `lg` (16px)
- Handle: barre grise `#3A3A3A`, width 40px, height 4px, centrée en haut
- Padding: `md` (16px)
- Animation: slide up 350ms, easing spring
- Backdrop: `#000000` à 60%

### 8.6 Bottom Navigation Bar

- Fond: `#1A1A1A` (même que canvas)
- Bordure top: `1px` solid `#3A3A3A`
- Height: `56px`
- Icon size: `24px`
- Label: `caption-sm` (11px), visible uniquement sur l'onglet actif
- Actif: icône + label en `#00C805`
- Inactif: icône en `#AAAAAA`

### 8.7 Chat Bubbles

**Message envoyé (moi) :**
- Fond: `#00C805` (texte `#000000`)
- Radius: `12px` (top-left `12px`, top-right `12px`, bottom-left `4px`, bottom-right `12px`)
- Alignement: droite
- Max width: 75% de l'écran

**Message reçu (autre) :**
- Fond: `#2E2E2E` (texte `#F5F5F5`)
- Radius: `12px` (top-left `12px`, top-right `12px`, bottom-left `12px`, bottom-right `4px`)
- Alignement: gauche
- Max width: 75% de l'écran

**Message vocal :**
- Waveform: barres vertes `#00C805` (envoyé) ou `#AAAAAA` (reçu)
- Bouton play: cercle 32px, fond `#00C805`, icône triangle blanc
- Durée: `caption` à côté
- Progress bar: ligne fine sous la waveform

### 8.8 Toggle Switch (EN LIGNE)

- Size: `52×28px`
- Track off: `#3A3A3A`
- Track on: `#00C805`
- Thumb: blanc, `24px` diameter
- Animation: 150ms fast
- Label à gauche: "EN LIGNE" (vert) / "HORS LIGNE" (gris)

### 8.9 Progress Indicators

- **Linear:** barre `#3A3A3A` avec fill `#00C805`, height 4px, radius 2px
- **Circular:** stroke `#3A3A3A`, fill `#00C805`, stroke-width 3px
- **Step indicator (KYC):** cercles connectés par des lignes — actif `#00C805`, complété ✓ vert, inactif `#3A3A3A`

---

## 9. Screen Templates

### 9.1 Accueil Usager

```
┌──────────────────────────────────────┐
│  [Avatar]  Bonjour, Amadou      [🔔] │
│                                      │
│  Que cherchez-vous ?                 │
│  ┌────────────────────────────────┐  │
│  │ 🔍  Plombier, électricien...   │  │
│  └────────────────────────────────┘  │
│                                      │
│  ── Catégories ──                    │
│  [🔧]  [⚡]  [🧱]  [🪚]  [🎨]  [...] │
│  Plomb  Élec   Maçon  Menu  Peint    │
│                                      │
│  ── Populaires près de vous ──       │
│  [Artisan Card]                      │
│  [Artisan Card]                      │
│  [Artisan Card]                      │
│                                      │
│  [Voir tous →]                       │
└──────────────────────────────────────┘
│  🏠      📋      💬      👤         │
└──────────────────────────────────────┘
```

### 9.2 Résultats de Recherche

```
┌──────────────────────────────────────┐
│  ←  Plombiers à Almadies    [🗺️Liste]│
│  ┌────────────────────────────────┐  │
│  │ 🔍  [query]              [✕]   │  │
│  └────────────────────────────────┘  │
│                                      │
│  Filtres: [Note ⭐] [Prix 💰] [🔵]   │
│  12 résultats                        │
│  ─────────────────                   │
│  [Artisan Card]                      │
│  [Artisan Card]                      │
│  [Artisan Card]                      │
│  [Artisan Card]                      │
│  ...                                 │
└──────────────────────────────────────┘
│  🏠      📋      💬      👤         │
└──────────────────────────────────────┘
```

### 9.3 Dashboard Artisan

```
┌──────────────────────────────────────┐
│  [🟢 EN LIGNE] ← toggle         [🔔] │
│                                      │
│  ── Demandes entrantes (3) ──       │
│  ┌────────────────────────────────┐  │
│  │ 🔧 Fuite d'eau • Médina        │  │
│  │ URGENT • Il y a 5 min          │  │
│  │ [Refuser]          [Accepter]   │  │
│  └────────────────────────────────┘  │
│                                      │
│  ── Aujourd'hui ──                   │
│  09:00  Installation compteur        │
│         Amadou Ba • Plateau          │
│  14:00  Réparation prise électrique   │
│         Fatou Sow • Almadies         │
│                                      │
│  ── Cette semaine ──                 │
│  3 bookings confirmés                │
│  ★ 4.8 (12 avis)                     │
└──────────────────────────────────────┘
│  🏠      📋      💬      👤         │
└──────────────────────────────────────┘
```

### 9.4 Chat

```
┌──────────────────────────────────────┐
│  ←  Moussa Diallo            [📞]    │
│  🔵 Vérifié+ • En ligne              │
│ ──────────────────────────────────── │
│                                      │
│  ┌────────────────────┐              │
│  │ Bonjour, je suis   │              │
│  │ disponible à 14h   │              │
│  └────────────────────┘              │
│              ┌────────────────────┐  │
│              │ Parfait, à 14h     │  │
│              │ chez moi           │  │
│              └────────────────────┘  │
│              ┌────────────────────┐  │
│              │ 🎵 0:14 ▶          │  │
│              └────────────────────┘  │
│                                      │
│ ──────────────────────────────────── │
│  [📷]  ┌──────────────────┐  [🎤]   │
│        │ Taper un message │         │
│        └──────────────────┘          │
└──────────────────────────────────────┘
```

---

## 10. Iconographie

**Style :** Material Icons (outline, pas filled) — cohérent avec le style Uber/Robinhood.

| Icône | Usage |
|---|---|
| `home_outlined` | Accueil (actif: `home`) |
| `receipt_long_outlined` | Activité/Bookings |
| `chat_bubble_outline` | Messages |
| `person_outline` | Profil |
| `search` | Recherche |
| `location_on` | Zone/Adresse |
| `star` / `star_border` | Note |
| `check_circle` | Vérifié |
| `verified` | Vérifié+ |
| `mic` | Message vocal |
| `camera_alt` | Prendre photo |
| `photo_library` | Galerie |
| `phone` | Appel |
| `send` | Envoyer message |
| `warning_amber` | Urgence |
| `flag` | Signaler |
| `block` | Bloquer |
| `schedule` | Planifier |
| `check` | Confirmer |
| `close` | Annuler/Fermer |

---

## 11. Patterns d'Interaction

### 11.1 Swipe Actions

| Context | Swipe gauche | Swipe droite |
|---|---|---|
| Demande entrante (artisan) | Refuser (rouge) | Accepter (vert) |
| Message (liste) | Supprimer | Épingler |
| Booking (liste) | Annuler | Contacter |

### 11.2 Haptic Feedback

| Action | Type |
|---|---|
| Toggle EN LIGNE | `HapticFeedback.mediumImpact()` |
| Accepter booking | `HapticFeedback.lightImpact()` |
| Envoyer message | `HapticFeedback.selectionClick()` |
| Erreur validation | `HapticFeedback.heavyImpact()` |
| Confirmation finale | `HapticFeedback.vibrate([50, 50, 50])` |

### 11.3 Pull-to-Refresh

- Disponible sur: liste de recherche, activité, messages
- Spinner vert `#00C805` sur fond `#1A1A1A`
- Pas sur: screens de détail, chat, formulaires

---

## 12. Guidelines de Mise en Page

### 12.1 Safe Areas

- Respecter `MediaQuery.padding` pour notch/home indicator
- Bottom nav: au-dessus du home indicator
- Status bar: fond `#1A1A1A`, texte clair

### 12.2 Scroll Behavior

- Les listes de cartes utilisent `ListView.separated` avec `separatorBuilder` (1px `#3A3A3A`)
- Les bottom sheets ont `draggableScrollableSheet`
- Le chat scroll automatiquement vers le bas à l'ouverture

### 12.3 Keyboard Handling

- Les formulaires dans les bottom sheets doivent éviter le clavier (`resizeToAvoidBottomInset: true`)
- Le bouton CTA reste visible au-dessus du clavier
- Le chat field reste ancré en bas

---

## 13. Dark Mode Only

ArtisanConnect est **dark-only**. Pas de thème clair pour le MVP.

**Raison :**
1. Cohérence avec le style Uber/Robinhood
2. Réduction de la consommation batterie (écrans OLED)
3. Moins de complexité de développement
4. Le canvas sombre fait ressortir les informations critiques

---

## 14. Do's and Don'ts

### Do
- ✅ Utiliser le vert `#00C805` uniquement pour les actions positives et confirmations
- ✅ Garder les cartes compactes — l'information essentielle d'abord
- ✅ Utiliser les pills pour les tags et statuts
- ✅ Animer les transitions de navigation (200ms)
- ✅ Toujours montrer un état vide avec illustration + action

### Don't
- ❌ Ne pas utiliser le vert pour du texte décoratif ou des bordures
- ❌ Ne pas surcharger les cartes avec trop d'informations
- ❌ Ne pas utiliser de couleurs autres que vert/rouge/orange/bleu pour les statuts
- ❌ Ne pas animer les éléments de manière décorative (pas de confetti, pas de bounce excessif)
- ❌ Ne pas utiliser de thème clair
