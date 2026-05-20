# Phase 5 — Stitch Screen Prompts

> **Stitch Project:** `projects/18396536918942162697` (ArtisanConnect)
> **Design System:** Dark mode, Inter font, `#00C805` accent, `#1A1A1A` canvas, 8px roundness
> **Device:** MOBILE

## Screens to Generate

### Screen 1: Chat List (Conversations)
**Purpose:** Shows all active conversations with last message preview.

```
ArtisanConnect - Chat List: Dark mobile app (#1A1A1A). Header "Messages". Search bar at top (optional). Scrollable list of conversation items. Each item: 48px circular avatar left, artisan/customer name in title (17px), last message preview in body-muted (15px, truncated), timestamp in caption-muted right-aligned, unread badge (green circle with number) if unread. Online indicator: small green dot on avatar if user is online. Gated conversation (booking not yet accepted): grayed out with lock icon and text "Disponible après acceptation". Empty state: Chat bubble illustration, "Aucun message", "Vos conversations apparaîtront ici après une réservation", green "Trouver un artisan" button. Bottom nav bar with Messages tab active (green).
```

### Screen 2: Chat Screen (Text + Voice Messages)
**Purpose:** Full chat interface with text input, voice recording, and message bubbles.

```
ArtisanConnect - Chat Screen: Dark mobile app (#1A1A1A). Header: Back arrow, artisan name + photo, "Vérifié+ • En ligne" subtitle in green, phone icon right for voice call. Message area: Scrollable list of message bubbles. Sent messages (right-aligned): green (#00C805) background, black text, 12px radius (bottom-left 4px). Received messages (left-aligned): surface-2 (#2E2E2E) background, white text, 12px radius (bottom-right 4px). Voice message bubble: waveform visualization in green/gray, play button (circle 32px), duration "0:14", progress bar below. Timestamps between message groups in caption-muted. Input bar at bottom: Camera icon left, text input field (48px height, "Taper un message..."), microphone icon right (long-press to record). When recording: red pulsing circle, "Relâcher pour envoyer", timer "0:05". Gated state (no booking): overlay with "Chat disponible après acceptation de la réservation".
```

### Screen 3: Voice Call Screen
**Purpose:** P2P voice call interface with call controls.

```
ArtisanConnect - Voice Call Screen: Dark mobile app (#1A1A1A). Full screen dark background. Center: Large circular avatar (120px) of caller, name in display-2 (28px) below, "Appel vocal..." or "En appel 02:34" in body-muted. Call status: "Sonnerie..." (outgoing), "Appel entrant" (incoming with Accept/Decline buttons), "Connecté" (active call). Active call controls at bottom: 3 circular buttons (64px) — Mute (microphone with slash), Speaker (speaker icon), End Call (red phone icon, larger 72px). Incoming call: 2 large buttons — green "Accepter" (phone icon) and red "Refuser" (phone with X). Call timer counts up in caption format. Background subtle pulse animation during ringing.
```

### Screen 4: Online Toggle Dashboard
**Purpose:** Artisan toggles availability and sees quick stats.

```
ArtisanConnect - Online Toggle Dashboard: Dark mobile app (#1A1A1A). Top section: Large toggle switch (52x28px) with "EN LIGNE" label in green when on, "HORS LIGNE" in gray when off. Toggle has haptic feedback visual cue. Below toggle: Quick stats row — "3 demandes aujourd'hui", "1 booking en cours", "★ 4.8". Section "Disponibilité": Time slots grid — Mon-Fri with morning/afternoon/evening toggles. "Définir mes horaires" button. Section "Zone de service": Current zones listed as chips with remove (X) button, "Ajouter une zone" button. Section "Notifications": Toggle switches for "Nouvelles demandes", "Rappels de booking", "Messages". Bottom nav bar.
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
