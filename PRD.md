# PRD — ArtisanConnect

> **Version :** 2.0
> **Date :** 2026-05-19
> **Statut :** Validé — prêt pour la planification technique
> **Stack :** Flutter (mobile) + Nhost (backend) + ConnectyCube (chat/calls) + FCM (notifications)
> **Marché :** Dakar, Sénégal — MVP 100% gratuit

---

## 1. Vision

ArtisanConnect est une marketplace mobile de mise en relation entre **artisans vérifiés et qualifiés** et les **usagers** à Dakar. Le produit résout le problème de confiance dans le secteur informel des services à domicile en offrant :

- Vérification d'identité des artisans (3 couches)
- Transparence tarifaire (frais de déplacement affichés)
- Système de notation communautaire
- Communication sécurisée (chat intégré avec messages vocaux + appels P2P)

**Phase 1 (MVP) :** 100% gratuit, acquisition de volume.
**Phase 2 (post-MVP) :** Monétisation via crédits (consultation de demandes) + abonnement optionnel.

---

## 2. Architecture Technique

### 2.1 Diagramme d'architecture

```
┌─────────────────────────────────────────────────────┐
│                    Application Flutter               │
│  ┌──────────┐  ┌──────────┐  ┌──────────────────┐   │
│  │  Auth    │  │  Chat    │  │  Recherche/      │   │
│  │  (Google)│  │  (text/  │  │  Booking         │   │
│  │          │  │  audio/  │  │  (Hasura subs)   │   │
│  │          │  │  call)   │  │                  │   │
│  └────┬─────┘  └────┬─────┘  └────────┬─────────┘   │
│       │              │                 │             │
│  ┌────┴──────────────┴─────────────────┴─────────┐   │
│  │           Cache Local (Isar)                   │   │
│  │  Offline queue + données essentielles         │   │
│  └────────────────────┬──────────────────────────┘   │
└───────────────────────┼──────────────────────────────┘
                        │
            ┌───────────┴───────────┐
            ▼                       ▼
┌───────────────────────┐   ┌───────────────────────┐
│      Nhost (BaaS)     │   │    ConnectyCube       │
│  ┌──────────────────┐ │   │  ┌──────────────────┐ │
│  │  Auth (Google)   │ │   │  │  Chat SDK        │ │
│  │  Hasura GraphQL  │ │   │  │  Voice/Video P2P │ │
│  │  Postgres + GIS  │ │   │  │  Real-time       │ │
│  │  Storage (S3)    │ │   │  └──────────────────┘ │
│  │  Serverless Func │ │   └───────────────────────┘
│  └────────┬─────────┘
│           │ Webhooks/Events
│           ▼
│  ┌──────────────────────┐
│  │  FCM (Push Notifs)   │
│  └──────────────────────┘
└──────────────────────────────┘
                        │
                        ▼
┌──────────────────────────────────────────────────────┐
│              Forest Admin (Admin Panel)                │
│  KYC review, litiges, gestion zones/catégories       │
└──────────────────────────────────────────────────────┘
```

### 2.2 Composants et responsabilités

| Composant | Rôle | Technologie |
|---|---|---|
| **Authentification** | Google OAuth, gestion sessions | Nhost Auth |
| **API & Base de données** | GraphQL API, permissions, Postgres | Nhost (Hasura + Postgres + PostGIS) |
| **Stockage fichiers** | Photos, KYC, messages vocaux | Nhost Storage (S3-compatible) |
| **Chat temps réel** | Messages texte/audio, présence | ConnectyCube Chat SDK |
| **Appels vocaux** | P2P voice calls (après booking accepté) | ConnectyCube WebRTC |
| **Notifications push** | Événements → FCM | Nhost Serverless Functions + Hasura Event Triggers |
| **Mode offline** | Cache local, file d'écriture | Isar (Flutter) |
| **Admin dashboard** | KYC review, modération, gestion | Forest Admin (connecté au Postgres Nhost) |

### 2.3 API — Opérations GraphQL principales

Les opérations sont auto-générées par Hasura à partir du schéma Postgres.

| Opération | Description | Rôle requis |
|---|---|---|
| `query artisan_profiles` | Liste artisans (filtres: catégorie, zone, note, frais) | `user` |
| `query artisan_profile_by_pk` | Détail artisan | `user` |
| `mutation insert_requests` | Créer demande ouverte | `user` (role=customer) |
| `subscription requests` | Suivi demandes en temps réel (zone) | `user` (role=artisan) |
| `mutation insert_bookings` | Créer réservation | `user` (role=customer) |
| `mutation update_bookings` | Accepter/refuser/mettre à jour statut | `user` (role=artisan ou customer) |
| `subscription bookings` | Suivi booking en temps réel | `user` |
| `mutation insert_messages` | Envoyer message (Nhost — stockage permanent) | `user` |
| `query messages` | Historique conversation | `user` |
| `mutation insert_reviews` | Créer avis | `user` (role=customer) |
| `mutation update_reviews` | Répondre à un avis | `user` (role=artisan) |
| `mutation insert_kyc_documents` | Soumettre KYC | `user` (role=artisan) |
| `query reports` | Liste litiges | `admin` |
| `mutation update_reports` | Résoudre litige | `admin` |

### 2.4 Hasura Event Triggers → Notifications

| Événement | Trigger | Action serverless function |
|---|---|---|
| `requests` INSERT | Nouvelle demande | Push aux artisans de la zone |
| `bookings` UPDATE | Statut changé | Push au client/artisan concerné |
| `messages` INSERT | Nouveau message | Push au destinataire |
| `kyc_documents` UPDATE | KYC reviewé | Push à l'artisan |
| `reviews` INSERT | Nouvel avis | Push à l'artisan |
| `reports` INSERT | Nouveau litige | Push à l'admin |

### 2.5 Structure du Projet Flutter

```
lib/
├── main.dart
├── core/
│   ├── constants/          # Couleurs, strings, dimensions
│   ├── theme/              # ThemeData (light/dark)
│   ├── utils/              # Helpers (formatage FCFA, dates, validation)
│   └── errors/             # Exceptions custom, error handlers
├── data/
│   ├── datasources/
│   │   ├── remote/
│   │   │   ├── graphql/    # Hasura GraphQL client (queries, mutations, subs)
│   │   │   ├── storage/    # Nhost Storage SDK (uploads)
│   │   │   └── chat/       # ConnectyCube SDK wrapper
│   │   └── local/          # Isar (cache offline)
│   ├── models/             # Data models (fromJson/toJson, GraphQL fragments)
│   └── repositories/       # Implémentations des repos
├── domain/
│   ├── entities/           # Domain entities
│   ├── repositories/       # Interfaces (abstract)
│   └── usecases/           # Cas d'utilisation
├── presentation/
│   ├── common/             # Widgets réutilisables
│   ├── screens/
│   │   ├── auth/           # Google login, onboarding, role selection
│   │   ├── home/           # Dashboard usager/artisan
│   │   ├── search/         # Recherche artisans (GPS + manuel)
│   │   ├── request/        # Demande ouverte
│   │   ├── booking/        # Réservation, détails, état
│   │   ├── chat/           # Conversations, messages texte/audio
│   │   ├── call/           # Écran appel vocal P2P
│   │   ├── profile/        # Profil, paramètres
│   │   ├── artisan/        # Profil artisan (détail)
│   │   ├── kyc/            # Soumission documents
│   │   ├── review/         # Notation
│   │   ├── report/         # Signalement
│   │   └── admin/          # Dashboard admin (si in-app)
│   └── widgets/            # Widgets spécifiques
├── services/
│   ├── auth_service.dart           # Google Auth + Nhost session
│   ├── notification_service.dart   # FCM
│   ├── sync_service.dart           # Offline sync (Isar ↔ GraphQL)
│   ├── location_service.dart       # GPS (hybrid zone detection)
│   └── chat_service.dart           # ConnectyCube wrapper
└── di/                     # Riverpod providers
```

---

## 3. Rôles et Permissions

### 3.1 Rôles Hasura

| Rôle | Clé | Accès |
|---|---|---|
| **Usager** | `user` (metadata: `role: customer`) | Créer des demandes, réserver, chatter, noter, signaler |
| **Artisan** | `user` (metadata: `role: artisan`) | Gérer son profil, recevoir/postuler aux demandes, chatter, appels |
| **Admin** | `admin` | Tout accès — validation KYC, modération, gestion litiges, statistiques |

**Modèle dual-role :** Tout utilisateur est `customer` par défaut. Un customer peut activer le mode artisan en complétant son profil + KYC. Le même compte peut être les deux rôles simultanément. Hasura vérifie le rôle via `X-Hasura-Role` header.

### 3.2 Matrice de permissions Hasura

| Collection | User (customer) | User (artisan) | Admin |
|---|---|---|---|
| `profiles` | `{ user_id: { _eq: X-Hasura-User-Id } }` + read artisans | `{ user_id: { _eq: X-Hasura-User-Id } }` + read customers liés | Tout |
| `artisan_profiles` | Read (public) | Read/écrire le sien (`{ user_id: { _eq: X-Hasura-User-Id } }`) | Tout |
| `requests` | Créer, lire les siennes (`{ customer_id: { _eq: X-Hasura-User-Id } }`) | Lire (zone), postuler | Tout |
| `bookings` | Créer, lire les siennes | Lire/écrire les siennes | Tout |
| `reviews` | Créer (après booking), lire | Lire, répondre (1×) | Tout + suppression |
| `messages` | Envoyer/recevoir | Envoyer/recevoir | Lecture (litiges) |
| `kyc_documents` | Aucun | Soumettre les siens | Lire/valider/rejeter |
| `uploads` | Read ses uploads | Read ses uploads | Tout |
| `reports` | Créer | Créer | Tout + résolution |
| `zones` | Read | Read | CRUD |
| `categories` | Read | Read | CRUD |
| `skills` | Read | Read | CRUD |

---

## 4. Schéma de Données (Nhost/Postgres)

### 4.1 `auth.users` (natif Nhost — non modifiable)

Géré par Nhost Auth. Colonnes pertinentes :
- `id` (UUID)
- `email` (Google email)
- `created_at`
- `last_sign_in_at`

### 4.2 `profiles` (extension utilisateur)

| Champ | Type | Description |
|---|---|---|
| `id` | UUID | PK |
| `user_id` | UUID | FK → auth.users.id (unique) |
| `phone` | String | Numéro de téléphone (non vérifié MVP) |
| `first_name` | String | |
| `last_name` | String | |
| `avatar_url` | String | URL du fichier dans Nhost Storage |
| `role` | String | `customer` (default), `artisan` (après activation) |
| `preferred_language` | String | `fr` (prêt pour `wo`) |
| `notification_enabled` | Boolean | Default true |
| `created_at` | Timestamptz | |
| `updated_at` | Timestamptz | |

### 4.3 `categories`

| Champ | Type | Description |
|---|---|---|
| `id` | UUID | PK |
| `name` | String | Ex: "Plombier", "Électricien" |
| `slug` | String | Unique, ex: "plombier" |
| `icon` | String | Nom d'icône (Material/Flutter) |
| `description` | Text | |
| `is_active` | Boolean | |
| `sort_order` | Integer | Ordre d'affichage |

### 4.4 `skills`

| Champ | Type | Description |
|---|---|---|
| `id` | UUID | PK |
| `category_id` | UUID | FK → categories.id |
| `name` | String | Ex: "Réparation fuite" |
| `description` | Text | |

### 4.5 `artisan_profiles`

| Champ | Type | Description |
|---|---|---|
| `id` | UUID | PK |
| `user_id` | UUID | FK → profiles.user_id (unique) |
| `bio` | Text | Description de l'activité |
| `years_experience` | Integer | |
| `min_displacement_fee` | Integer | Frais min (FCFA) |
| `payment_methods` | JSONB | `["cash", "wave", "orange_money"]` |
| `is_verified` | Boolean | Badge vérifié de base |
| `is_verified_plus` | Boolean | Badge vérifié+ |
| `verification_status` | String | `pending`, `approved`, `rejected` |
| `average_rating` | Float | Calculé automatiquement (trigger) |
| `total_reviews` | Integer | |
| `total_completed_jobs` | Integer | |
| `search_vector` | TSVector | Full-text search (bio + skills) |
| `created_at` | Timestamptz | |
| `updated_at` | Timestamptz | |

### 4.6 `kyc_documents`

| Champ | Type | Description |
|---|---|---|
| `id` | UUID | PK |
| `artisan_id` | UUID | FK → artisan_profiles.id |
| `id_photo_key` | String | Clé S3 — photo identité |
| `professional_card_key` | String | Clé S3 — carte professionnelle |
| `selfie_key` | String | Clé S3 — selfie validation |
| `diploma_photos_keys` | JSONB | Clés S3 — diplômes (array) |
| `review_notes` | Text | |
| `reviewed_by` | UUID | FK → profiles.user_id (admin) |
| `reviewed_at` | Timestamptz | |
| `status` | String | `pending`, `approved`, `rejected` |
| `rejection_reason` | Text | |
| `created_at` | Timestamptz | |
| `updated_at` | Timestamptz | |

### 4.7 `zones`

| Champ | Type | Description |
|---|---|---|
| `id` | UUID | PK |
| `name` | String | Ex: "Plateau", "Almadies" |
| `parent_zone_id` | UUID | FK → zones.id (hiérarchie) |
| `type` | String | `commune` ou `quartier` |
| `coordinates` | GEOGRAPHY(POINT, 4326) | Point GPS (centre) |
| `is_active` | Boolean | |

### 4.8 `uploads` (métadonnées fichiers)

| Champ | Type | Description |
|---|---|---|
| `id` | UUID | PK |
| `user_id` | UUID | FK → profiles.user_id |
| `bucket` | String | Nhost Storage bucket |
| `storage_key` | String | Clé unique dans le bucket |
| `mime_type` | String | Ex: "image/jpeg", "audio/mp4" |
| `size_bytes` | Integer | |
| `purpose` | String | `avatar`, `kyc_id`, `kyc_card`, `kyc_selfie`, `kyc_diploma`, `review_photo`, `request_photo` |
| `created_at` | Timestamptz | |

### 4.9 Junction tables (M2M)

**`artisan_profile_categories`**
| Champ | Type | Description |
|---|---|---|
| `artisan_id` | UUID | FK → artisan_profiles.id |
| `category_id` | UUID | FK → categories.id |

**`artisan_profile_skills`**
| Champ | Type | Description |
|---|---|---|
| `artisan_id` | UUID | FK → artisan_profiles.id |
| `skill_id` | UUID | FK → skills.id |

**`artisan_profile_zones`**
| Champ | Type | Description |
|---|---|---|
| `artisan_id` | UUID | FK → artisan_profiles.id |
| `zone_id` | UUID | FK → zones.id |

### 4.10 `requests` (demandes ouvertes)

| Champ | Type | Description |
|---|---|---|
| `id` | UUID | PK |
| `customer_id` | UUID | FK → profiles.user_id |
| `category_id` | UUID | FK → categories.id |
| `description` | Text | |
| `zone_id` | UUID | FK → zones.id |
| `address_details` | Text | |
| `urgency` | String | `low`, `medium`, `high`, `emergency` |
| `status` | String | `open`, `in_progress`, `completed`, `cancelled`, `expired` |
| `assigned_artisan_id` | UUID | FK → artisan_profiles.id |
| `created_at` | Timestamptz | |
| `updated_at` | Timestamptz | |
| `expires_at` | Timestamptz | Auto-expiration 48h |

### 4.11 `bookings` (réservations directes)

| Champ | Type | Description |
|---|---|---|
| `id` | UUID | PK |
| `customer_id` | UUID | FK → profiles.user_id |
| `artisan_id` | UUID | FK → artisan_profiles.id |
| `category_id` | UUID | FK → categories.id |
| `description` | Text | |
| `zone_id` | UUID | FK → zones.id |
| `address_details` | Text | |
| `scheduled_date` | Timestamptz | |
| `status` | String | `pending`, `accepted`, `rejected`, `in_progress`, `completed`, `cancelled`, `no_show` |
| `payment_method` | String | `cash`, `wave`, `orange_money` |
| `payment_status` | String | `unpaid`, `paid`, `refunded` |
| `final_amount` | Integer | FCFA — optionnel |
| `cancellation_reason` | Text | |
| `cancelled_by` | String | `customer` ou `artisan` |
| `created_at` | Timestamptz | |
| `updated_at` | Timestamptz | |

### 4.12 `reviews`

| Champ | Type | Description |
|---|---|---|
| `id` | UUID | PK |
| `booking_id` | UUID | FK → bookings.id (unique) |
| `customer_id` | UUID | FK → profiles.user_id |
| `artisan_id` | UUID | FK → artisan_profiles.id |
| `rating` | Integer | 1-5 |
| `tags` | JSONB | `["ponctuel", "travail_propre", ...]` |
| `comment` | Text | Optionnel, max 500 |
| `photo_urls` | JSONB | URLs des photos (array, max 3) |
| `is_public` | Boolean | Default true |
| `artisan_response` | Text | Réponse (1× max, 300 car.) |
| `artisan_response_at` | Timestamptz | |
| `created_at` | Timestamptz | |
| `updated_at` | Timestamptz | |

### 4.13 `messages` (stockage permanent Nhost)

| Champ | Type | Description |
|---|---|---|
| `id` | UUID | PK |
| `connectycube_id` | String | ID du message ConnectyCube (pour déduplication) |
| `sender_id` | UUID | FK → profiles.user_id |
| `receiver_id` | UUID | FK → profiles.user_id |
| `booking_id` | UUID | FK → bookings.id (optionnel) |
| `request_id` | UUID | FK → requests.id (optionnel) |
| `content` | Text | Message texte |
| `audio_storage_key` | String | Clé S3 du fichier audio |
| `audio_duration_sec` | Integer | Durée en secondes |
| `message_type` | String | `text`, `audio`, `system` |
| `is_read` | Boolean | |
| `read_at` | Timestamptz | |
| `created_at` | Timestamptz | |

### 4.14 `reports` (litiges)

| Champ | Type | Description |
|---|---|---|
| `id` | UUID | PK |
| `reporter_id` | UUID | FK → profiles.user_id |
| `reported_user_id` | UUID | FK → profiles.user_id |
| `booking_id` | UUID | FK → bookings.id |
| `reason` | String | `no_show`, `poor_work`, `overcharging`, `harassment`, `other` |
| `description` | Text | |
| `evidence_photo_urls` | JSONB | URLs (array) |
| `status` | String | `open`, `under_review`, `resolved`, `dismissed` |
| `resolution_notes` | Text | |
| `resolved_by` | UUID | FK → profiles.user_id (admin) |
| `resolved_at` | Timestamptz | |
| `created_at` | Timestamptz | |
| `updated_at` | Timestamptz | |

### 4.15 `blocks` (blocages)

| Champ | Type | Description |
|---|---|---|
| `id` | UUID | PK |
| `blocker_id` | UUID | FK → profiles.user_id |
| `blocked_id` | UUID | FK → profiles.user_id |
| `reason` | String | `comportement_inapproprié`, `harcèlement`, `arnaque`, `autre` |
| `reason_details` | Text | |
| `created_at` | Timestamptz | |

### 4.16 `app_settings`

| Champ | Type | Description |
|---|---|---|
| `id` | UUID | PK |
| `key` | String | Unique |
| `value` | JSONB | |

Clés : `monetization_mode`, `credit_price_per_unit`, `subscription_prices`, `request_expiry_hours`, `max_displacement_fee`

### 4.17 `credit_transactions` (V2 — monétisation)

| Champ | Type | Description |
|---|---|---|
| `id` | UUID | PK |
| `artisan_id` | UUID | FK → artisan_profiles.id |
| `type` | String | `purchase`, `consumption`, `refund`, `bonus` |
| `amount` | Integer | |
| `balance_after` | Integer | |
| `reference_id` | UUID | |
| `payment_reference` | String | |
| `created_at` | Timestamptz | |

### 4.18 `subscriptions` (V2 — monétisation)

| Champ | Type | Description |
|---|---|---|
| `id` | UUID | PK |
| `artisan_id` | UUID | FK → artisan_profiles.id |
| `plan` | String | `basic`, `premium` |
| `start_date` | Date | |
| `end_date` | Date | |
| `status` | String | `active`, `expired`, `cancelled` |
| `auto_renew` | Boolean | |
| `payment_reference` | String | |
| `created_at` | Timestamptz | |
| `updated_at` | Timestamptz | |

---

## 5. Fonctionnalités Détaillées

### 5.1 Authentification

**Flux :**
1. L'utilisateur clique "Continuer avec Google"
2. Nhost Auth gère le flux OAuth → JWT
3. Si nouveau : écran onboarding (téléphone, prénom, nom, rôle)
4. Si existant : redirection vers le dashboard

**Onboarding artisan (2 étapes) :**
- **Étape 1 :** Google Auth → accès limité (explorer, pas recevoir de demandes)
- **Étape 2 :** Complétion profil + soumission KYC → accès complet après validation

**Sécurité :**
- JWT géré par Nhost (expiration 15 min + refresh 7 jours)
- Numéro de téléphone collecté mais **non vérifié** (MVP)
- Rate limiting côté client sur les tentatives de connexion

### 5.2 Vérification KYC

**Documents requis :**
1. Photo d'identité (pièce d'identité)
2. Photo de la carte professionnelle
3. Selfie du visage (validation manuelle MVP)

**Workflow :**
```
Artisan soumet → status: pending
       ↓
Admin review (Forest Admin)
       ↓
    ┌──┴──┐
    ↓     ↓
 approved  rejected (+ raison)
    ↓         ↓
 is_verified  peut resoumettre
```

**Badge Vérifié+ :**
- Requis : KYC approuvé + diplômes validés + min 5 avis positifs
- Avantage : priorité dans les résultats de recherche

### 5.3 Recherche et Mise en Relation

**Mode 1 — Recherche libre :**
- Filtres : catégorie, zone, note min, frais de déplacement max
- Tri : score de pertinence (computed field Hasura)
  - `score = (average_rating * 0.5) + (is_verified::int * 0.3) + (is_verified_plus::int * 0.2)`
- Pagination : 20 résultats par page
- Full-text search sur bio + compétences (Postgres tsvector)

**Mode 2 — Demande ouverte :**
- L'usager poste : catégorie + description + zone + urgence + photos optionnelles
- Notification push à tous les artisans de la zone (Hasura event → FCM)
- Les artisans peuvent postuler
- L'usager voit les candidatures et choisit
- Expiration automatique après 48h (cron Nhost function)

**Mode 3 — Réservation directe :**
- L'usager sélectionne un artisan → crée un booking avec date/heure
- L'artisan accepte ou refuse
- Si accepté → statut `accepted`, notification + Hasura subscription update

### 5.4 Chat Intégré

**Architecture dual-write :**
1. Flutter écrit le message dans Nhost Postgres (source permanente)
2. Si succès → Flutter envoie via ConnectyCube SDK (livraison temps réel)
3. ConnectyCube gère la présence, les indicateurs de saisie, la livraison

**Types de messages :**
- Texte (max 2000 caractères)
- Audio (.m4a, max 2 minutes, compression AAC 64kbps côté Flutter)
- Système (ex: "Réservation acceptée", "Intervention terminée")

**Règles :**
- Chat disponible uniquement après un booking accepté ou une demande ouverte avec candidature
- Historique permanent dans Nhost Postgres
- ConnectyCube : rétention 1 mois (free tier) — Nhost est la source de vérité
- Admin peut lire les messages en cas de litige (via Forest Admin sur Postgres)
- Messages envoyés offline → file Isar, synchronisés au retour réseau

### 5.5 Appels Vocaux P2P

**Via ConnectyCube WebRTC SDK.**

**Règles d'accès :**
- Disponible uniquement après qu'un booking passe en statut `accepted`
- Pas d'appel avant — les messages texte/audio suffisent pour la clarification
- Pas d'appel après `completed` ou `cancelled`

**Fonctionnalités :**
- Appel vocal 1:1
- Notification d'appel entrant via ConnectyCube
- Historique des appels (timestamp, durée) stocké dans Nhost (collection `call_logs` V2)

### 5.6 Système de Notation

**Déclencheur :** Disponible après qu'un booking passe en statut `completed`.

**Champs :**
- Note : 1-5 étoiles (obligatoire)
- Tags : sélection multiple parmi une liste prédéfinie
- Commentaire : texte libre (optionnel, max 500 caractères)
- Photos : jusqu'à 3 photos du résultat (optionnel)

**Règles :**
- 1 avis par booking
- Non anonyme (nom de l'usager affiché)
- Artisan peut répondre 1 fois (max 300 caractères)
- Suppression uniquement par admin en cas de litige validé
- `average_rating` : moyenne pondérée sur les 12 derniers mois (trigger Postgres)

### 5.7 Notifications Push

**Architecture :**
```
DB change → Hasura Event Trigger → Nhost Serverless Function → FCM → Device
```

| Événement | Destinataire | Canal |
|---|---|---|
| Nouvelle demande ouverte | Artisans de la zone | Push |
| Candidature reçue | Usager | Push |
| Booking accepté/refusé | Usager | Push |
| Nouveau message | Destinataire | Push |
| KYC validé/rejeté | Artisan | Push |
| Rappel RDV (2h avant) | Artisan + Usager | Push |
| Nouveau review | Artisan | Push |
| Litige créé | Admin | Push |
| Appel entrant | Destinataire | Push (high priority) |

**Tokens FCM :** stockés dans `profiles.fcm_token` (mis à jour à chaque login).

### 5.8 Mode Offline

**Données cachées localement (Flutter — Isar) :**
- Profil utilisateur
- Bookings à venir (30 jours)
- Conversations récentes (50 derniers messages, lus depuis Nhost)
- Résultats de recherche récents (cache 1h)
- Zones et catégories (statiques)

**File d'écriture offline :**
- Messages envoyés sans connexion → stockés dans Isar
- Synchronisation automatique au retour du réseau
- Stratégie de sync : fetch `where: { updated_at: { _gt: last_sync_timestamp } }` pour chaque collection
- Gestion des conflits : dernier écrit gagne (sauf pour les bookings)

### 5.9 Gestion des Litiges

**Flux :**
1. Usager ou artisan crée un report (motif obligatoire + description + preuves)
2. Notification à l'admin (Hasura event → FCM)
3. Admin investigue (Forest Admin: accès chat, historique, photos)
4. Admin résout : `resolved` (sanction) ou `dismissed` (non fondé)
5. Notification aux deux parties

**Sanctions possibles (V2) :**
- Avertissement
- Suspension temporaire (7 jours)
- Suspension permanente

### 5.10 Blocage Utilisateur

- Motif obligatoire (liste : `comportement_inapproprié`, `harcèlement`, `arnaque`, `autre`)
- Détails optionnels
- L'utilisateur bloqué ne peut plus :
  - Voir le profil du bloqueur
  - Envoyer de messages
  - Répondre à ses demandes/bookings
  - Lancer un appel P2P
- Unilatéral (pas de notification au bloqué)

### 5.11 Détection de Zone (Hybride)

1. **Essai GPS :** L'app demande la permission location → détecte la position → trouve la zone la plus proche via PostGIS (`ST_Distance`)
2. **Fallback manuel :** Si GPS refusé ou indisponible → dropdown des zones de Dakar
3. L'utilisateur peut toujours override manuellement

---

## 6. Booking State Machine

```
                    ┌─────────────────────────────┐
                    │                             │
   customer         ▼                             │
  ┌───────┐    ┌─────────┐  artisan   ┌──────────┐│
  │pending├───►│accepted ├───────────►│in_progress││
  └───┬───┘    └────┬────┘            └─────┬────┘│
      │             │                       │     │
      │ artisan     │ artisan               │     │
      ▼             ▼                       ▼     │
  ┌──────────┐ ┌──────────┐           ┌──────────┐│
  │rejected  │ │cancelled │           │completed │├──► review
  └──────────┘ └──────────┘           └──────────┘│
      ▲             ▲                       ▲     │
      │             │                       │     │
      │             │  either party         │     │
      │             └───────────────────────┼─────┘
      │                                     │
      │  auto-cancel (24h)                  │
      └─────────────────────────────────────┘
```

**Règles :**
- `pending` → auto-cancel après 24h sans réponse (cron Nhost function)
- `accepted` → soit partie peut annuler (raison obligatoire, tracké)
- `completed` → review disponible (1× par booking)
- `no_show` → customer signale après l'heure prévue + 30min de grâce

---

## 7. Contraintes et Exigences Non-Fonctionnelles

### 7.1 Performance

| Métrique | Cible |
|---|---|
| Temps de lancement app | < 2 secondes |
| Temps de recherche | < 1 seconde |
| Envoi message | < 500ms (online) |
| Upload photo (compressée) | < 3 secondes |
| Taille APK | < 30 MB |

### 7.2 Sécurité

- JWT Nhost avec expiration courte (15 min) + refresh token (7 jours)
- HTTPS obligatoire
- Documents KYC : bucket S3 privé, accès admin uniquement via Hasura permissions
- Validation des inputs côté client ET serveur (Hasura check constraints)
- Pas de stockage de données sensibles en clair côté mobile
- ConnectyCube : les messages sont chiffrés en transit

### 7.3 Compression des Fichiers

| Type | Format | Taille max | Résolution |
|---|---|---|---|
| Photo profil | JPEG | 500 KB | 800×800 |
| Photo KYC | JPEG | 1 MB | 1200×1600 |
| Photo review | JPEG | 1 MB | 1200×900 |
| Message vocal | M4A (AAC) | 2 MB | 64 kbps, max 2 min |

### 7.4 Disponibilité

- Nhost : hébergé sur leur infrastructure cloud (SLA 99.9%)
- ConnectyCube : infrastructure cloud (SLA 99.5% free tier)
- SLA cible global : 99.5%

### 7.5 Conformité

- Données personnelles : conformité avec la loi sénégalaise sur la protection des données
- Consentement explicite pour la collecte de données (Google Auth scope + phone)
- Droit à la suppression des données (RGPD-like)
- Documents KYC : retention 2 ans après suppression du compte

---

## 8. Critères d'Acceptation MVP

### 8.1 Must Have (P0)

- [ ] Inscription usager par Google Auth + onboarding (téléphone, nom, rôle)
- [ ] Inscription artisan par Google Auth + onboarding 2 étapes (profil + KYC)
- [ ] Soumission KYC (3 documents obligatoires, upload Nhost Storage)
- [ ] Validation KYC par admin (Forest Admin)
- [ ] Recherche d'artisans par catégorie + zone (PostGIS + full-text)
- [ ] Création de demande ouverte
- [ ] Réservation directe d'un artisan
- [ ] Acceptation/refus de booking par l'artisan
- [ ] Chat intégré (texte + audio, dual-write ConnectyCube + Nhost)
- [ ] Appels vocaux P2P (ConnectyCube, après booking accepté)
- [ ] Système de notation (étoiles + tags + photos)
- [ ] Notifications push (Hasura events → Nhost functions → FCM)
- [ ] Mode offline (Isar cache + sync GraphQL delta)
- [ ] Signalement/litige avec médiation admin
- [ ] Blocage utilisateur avec motif
- [ ] Dashboard admin Forest Admin fonctionnel

### 8.2 Should Have (P1)

- [ ] Badge "Vérifié+" pour artisans avec diplômes
- [ ] Réponse de l'artisan aux avis
- [ ] Photos dans les demandes ouvertes
- [ ] Tri des résultats par score de pertinence
- [ ] Historique des conversations (via Nhost Postgres)

### 8.3 Nice to Have (P2 / V2)

- [ ] Matching automatique (algo de recommandation)
- [ ] GPS temps réel (position de l'artisan en live)
- [ ] Système de crédits (consultation de demandes)
- [ ] Abonnement mensuel
- [ ] Paiement Wave/Orange Money intégré
- [ ] Support Wolof (i18n)
- [ ] Typing indicator dans le chat
- [ ] Statistiques avancées (dashboard custom)
- [ ] Expansion hors Dakar
- [ ] Migration vers Directus (si MVP validé)

---

## 9. Glossaire

| Terme | Définition |
|---|---|
| **Usager / Client** | Personne qui cherche un artisan pour un service |
| **Artisan** | Personne qui offre un service (plombier, électricien, etc.) |
| **KYC** | Know Your Customer — processus de vérification d'identité |
| **Demande ouverte** | Post public d'un usager visible par les artisans de la zone |
| **Booking** | Réservation directe entre un usager et un artisan |
| **Zone** | Commune ou quartier de Dakar |
| **Badge Vérifié** | Artisan dont le KYC a été approuvé |
| **Badge Vérifié+** | Artisan vérifié + diplômes validés + bonne réputation |
| **Crédit** | Unité de monétisation (1 crédit = 1 demande consultée) — V2 |
| **FCFA** | Franc CFA — devise utilisée au Sénégal |

---

## 10. Décisions Architecturales (ADRs)

### ADR-001 : Nhost comme backend MVP

**Décision :** Utiliser Nhost (BaaS open-source) comme backend pour le MVP.
**Raison :** Free tier généreux (10k MAU, 500MB Postgres, 1GB storage). GraphQL natif via Hasura. Auth Google intégrée. Serverless functions pour les notifications. Auto-hébergé — pas d'infrastructure à gérer.
**Alternatives rejetées :** Directus (nécessite un VPS à gérer, moins bon pour le temps réel), Firebase (limites sur les requêtes complexes et la géolocalisation), backend custom (trop long pour le MVP).
**Migration :** Si le MVP est validé, migration prévue vers Directus. Schéma optimisé pour Nhost maintenant, script de migration écrit plus tard.

### ADR-002 : Flutter pour le mobile

**Décision :** Application mobile cross-platform avec Flutter.
**Raison :** Une seule codebase pour Android + iOS. Performance quasi-native. Excellent support offline. SDKs ConnectyCube et GraphQL disponibles.
**Alternatives rejetées :** React Native (équipe ne maîtrise pas), natif Android/iOS (2 codebases, trop cher).

### ADR-003 : ConnectyCube pour chat et appels

**Décision :** ConnectyCube (free tier) pour le chat temps réel et les appels vocaux P2P. Dual-write vers Nhost Postgres pour le stockage permanent.
**Raison :** SDK Flutter mature. Chat + voice calls dans un seul service. Free tier suffisant pour 1,000 premiers utilisateurs. Évite de construire un serveur WebSocket custom.
**Limites acceptées :** 1,000 users max (free tier), rétention messages 1 mois. Compensé par le dual-write Nhost.
**Alternatives rejetées :** Chat custom (trop complexe pour le MVP), WhatsApp (platform leakage, pas de traçabilité).

### ADR-004 : Google Auth + téléphone non vérifié

**Décision :** Authentification via Google OAuth. Numéro de téléphone collecté mais non vérifié pour le MVP.
**Raison :** $0 coût d'auth. Pas de dépendance Twilio/SMS. Onboarding en 1 tap. Le téléphone non vérifié est acceptable pour valider le concept — la vérification sera ajoutée en V2.
**Alternatives rejetées :** Phone OTP via Twilio (coût ~$85 pour 2,000 users, problèmes de livraison au Sénégal), email-only (mauvais UX pour le marché cible).

### ADR-005 : Forest Admin pour le dashboard admin

**Décision :** Forest Admin (free tier) connecté au Postgres Nhost pour l'interface d'administration.
**Raison :** Nhost n'a pas de dashboard admin intégré. Forest Admin se connecte directement au Postgres, permet de construire des interfaces KYC/modération rapidement. Free pour 5 users admin.
**Alternatives rejetées :** Dashboard Flutter custom (trop de travail), Hasura Console (pas conçu pour les workflows opérationnels).

### ADR-006 : Isar + sync manuelle pour le mode offline

**Décision :** Isar pour le cache local Flutter, avec une logique de synchronisation manuelle via des requêtes GraphQL delta (`updated_at > last_sync`).
**Raison :** Isar est rapide, léger, et bien intégré à Flutter. La sync manuelle est prévisible et fonctionne bien avec le modèle GraphQL.
**Alternatives rejetées :** SQLite (plus lourd), cache GraphQL in-memory (non persistant), pas de offline (inacceptable pour le contexte sénégalais).

### ADR-007 : Monétisation différée

**Décision :** MVP 100% gratuit, monétisation en Phase 2.
**Raison :** La priorité est l'acquisition de volume et la construction de la confiance. La monétisation prématurée freinerait l'adoption.
**Impact :** Structure de données prévue dès le départ (credit_transactions, subscriptions, app_settings) pour une transition transparente.

---

## 11. Risques et Mitigations

| Risque | Impact | Probabilité | Mitigation |
|---|---|---|---|
| Faible adoption initiale (pas assez d'artisans) | Haut | Moyenne | Recrutement actif d'artisans avant lancement. Campagne terrain à Dakar. |
| Faux documents KYC | Haut | Moyenne | Vérification manuelle attentive. Possibilité de retrait de badge. |
| Platform leakage (usagers/artisans se passent de l'app) | Moyen | Haute | Chat intégré avec historique utile. Fidélisation par la réputation. Appels P2P pour éviter l'échange de numéros. |
| Connexion réseau instable | Moyen | Haute | Mode offline robuste. Cache local + sync automatique. |
| Litiges non résolus | Haut | Moyenne | Processus de médiation clair. Sanctions progressives. |
| ConnectyCube free tier limits (1k users) | Moyen | Moyenne | Dual-write Nhost pour la data. Upgrade à $29/mo si >1k users. |
| Nhost free tier storage (1GB) | Moyen | Moyenne | Compression agressive côté client. Nettoyage automatique des fichiers orphelins. |
| Google Auth adoption (artisans sans compte Google) | Moyen | Faible | La pénétration Google au Sénégal est >80%. Fallback email/password en V2 si nécessaire. |

---

## 12. Métriques de Succès MVP

| Métrique | Cible (3 mois post-lancement) |
|---|---|
| Artisans vérifiés actifs | 200+ |
| Usagers inscrits | 2 000+ |
| Bookings complétés/mois | 500+ |
| Note moyenne des artisans | ≥ 4.0/5 |
| Taux de rétention usagers (30j) | ≥ 30% |
| Temps moyen de réponse à une demande | < 2 heures |
| Taux de litiges | < 3% des bookings |

---

## 13. Annexes

### 13.1 Communes de Dakar (référence)

Almadies, Grand Dakar, Grand Yoff, Guédiawaye, Médina, Parcelles Assainies, Patte d'Oie, Plateau, Point E, Fann, HLM, Colobane, Dakar Plateau, Fann-Point E-Amitié, Gueule Tapée-Fass-Colobane, HLM Grand Yoff, Maristes, Ngor, Ouakam, Sacré-Cœur, Yoff.

### 13.2 Catégories de Métiers (liste initiale)

Plombier, Électricien, Maçon, Menuisier, Peintre, Serrurier, Climaticien (climatisation), Jardinier, Mécanicien, Technicien électroménager, Tapissier, Vitrier, Étancheur.

### 13.3 Tags d'Avis (liste prédéfinie)

`ponctuel`, `travail_propre`, `prix_respecté`, `communicatif`, `professionnel`, `rapide`, `materiel_de_qualite`, `a_nettoyé_apres`, `respectueux`, `disponible`

### 13.4 Budget Estimé MVP (3 mois)

| Service | Coût |
|---|---|
| Nhost | $0 (free tier) |
| ConnectyCube | $0 → $29/mo si >1k users |
| Google Auth | $0 |
| Forest Admin | $0 (free tier, 5 users) |
| FCM | $0 |
| **Total** | **$0 — $87** |
