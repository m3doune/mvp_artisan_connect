# CONTEXT — ArtisanConnect

> **Domain :** Marketplace de services à domicile — Dakar, Sénégal
> **Phase :** MVP (gratuit)
> **Date :** 2026-05-19

---

## Glossaire

| Terme | Définition |
|---|---|
| **Usager / Client** | Personne qui cherche un artisan pour un service à domicile. Rôle par défaut de tout compte. |
| **Artisan** | Personne qui offre un service (plombier, électricien, maçon, etc.). S'active via complétion de profil + KYC. |
| **KYC** | Know Your Customer — processus de vérification d'identité en 3 couches : photo d'identité, carte professionnelle, selfie. |
| **Demande ouverte** | Post public créé par un usager, visible par les artisans dont la zone d'intervention correspond à la zone de la demande. Expiration après 48h. |
| **Booking** | Réservation directe entre un usager et un artisan spécifique, avec date/heure planifiée. Suit une machine d'états stricte. |
| **Zone** | Commune ou quartier de Dakar. Défini par un nom, un type (commune/quartier), et un point GPS central. |
| **Badge Vérifié** | Indicateur visuel qu'un artisan a passé la vérification KYC avec succès. |
| **Badge Vérifié+** | Indicateur supérieur : KYC approuvé + diplômes validés + minimum 5 avis positifs. Priorité dans les résultats de recherche. |
| **Crédit** | Unité de monétisation future (Phase 2). 1 crédit = consultation d'une demande ouverte. |
| **FCFA** | Franc CFA BCEAO — devise utilisée au Sénégal. Entier dans la base (pas de décimales). |
| **Dual-write** | Pattern d'écriture simultanée : ConnectyCube pour la livraison temps réel, Nhost Postgres pour le stockage permanent. |
| **Score de pertinence** | Formule de classement des artisans : `(average_rating × 0.5) + (is_verified × 0.3) + (is_verified_plus × 0.2)`. |

---

## Règles métier

### Rôles
- Tout utilisateur est `customer` par défaut après inscription.
- Un customer peut activer le rôle `artisan` en complétant son profil artisan et en soumettant un dossier KYC.
- Un même compte peut exercer les deux rôles simultanément.

### Chat & Communication
- Le chat (texte/audio) est disponible uniquement après qu'un booking est `accepted` ou qu'une demande ouverte a reçu une candidature.
- Les appels vocaux P2P sont disponibles uniquement après qu'un booking est `accepted`.
- Les messages sont stockés de manière permanente dans Nhost Postgres. ConnectyCube ne garde que 30 jours (free tier).
- Les numéros de téléphone ne sont jamais exposés entre usagers et artisans.

### Bookings
- Un booking `pending` expire automatiquement après 24h sans réponse de l'artisan.
- Après `accepted`, soit l'usager soit l'artisan peut annuler (raison obligatoire).
- Un booking `completed` débloque le droit de laisser un avis (1 avis par booking, non modifiable).
- Le statut `no_show` est déclenché par l'usager si l'artisan ne se présente pas à l'heure prévue + 30 min de grâce.

### Avis
- 1 avis par booking, non anonyme.
- L'artisan peut répondre 1 fois maximum (300 caractères).
- La note moyenne (`average_rating`) est calculée sur les 12 derniers mois.
- Seuls les admins peuvent supprimer un avis (en cas de litige validé).

### Litiges
- Un litige peut être créé par un usager ou un artisan, lié à un booking spécifique.
- L'admin investigue et résout : `resolved` (sanction) ou `dismissed` (non fondé).
- Pas de processus de dispute automatique dans le MVP — tout passe par l'admin.

### Blocage
- Unilatéral, sans notification au bloqué.
- Le bloqué ne peut plus voir le profil, envoyer de messages, répondre aux demandes, ni appeler.

### Zones
- Détection hybride : GPS d'abord, fallback manuel (dropdown) si GPS indisponible.
- Un artisan est visible par un usager si leurs zones d'intervention se correspondent.
- MVP : matching par point GPS (distance), pas par polygone.

---

## Décisions clés

- **Backend :** Nhost (Postgres + Hasura GraphQL + Auth + Storage)
- **Auth :** Google OAuth, téléphone collecté mais non vérifié (MVP)
- **Chat/Appels :** ConnectyCube (free tier) + dual-write Nhost
- **Admin :** Forest Admin (connecté au Postgres Nhost)
- **Offline :** Isar + sync manuelle delta GraphQL
- **Search :** PostGIS + full-text Postgres + computed field Hasura
- **Notifications :** Hasura event triggers → Nhost serverless functions → FCM
