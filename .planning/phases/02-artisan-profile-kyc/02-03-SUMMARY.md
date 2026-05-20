---
phase: 02-artisan-profile-kyc
plan: 03
subsystem: presentation, services, di
tags: [flutter, riverpod, graphql-subscription, fcm, kyc, dart, navigation]

# Dependency graph
requires:
  - phase: 02-01
    provides: KYC domain entities, GraphQL datasource, repository interfaces, KycGraphqlDatasource
  - phase: 02-02
    provides: KYC submission screen, image compression, storage datasource
provides:
  - GraphQL subscription for real-time KYC status changes (subscribeKycStatus)
  - KYC status screen with 3 visual states (pending/approved/rejected)
  - StatusBadge widget with color-coded icons
  - FCM notification handling (foreground messages, notification taps)
  - Navigation wiring: profile → KYC submission → KYC status → home/resubmit
  - /kyc-status/:artisanId route in GoRouter
affects:
  - 03-search-discovery (artisan search results need KYC status)
  - 04-open-requests-bookings (artisan dashboards need KYC status)

# Tech tracking
tech-stack:
  added: [graphql_flutter ^5.2.1]
  patterns:
    - "GraphQL subscription via WebSocketLink with auth headers"
    - "Stream<KycDocument> mapped from subscription responses"
    - "FCM foreground message handling with snackbar + navigation action"
    - "Global navigatorKey for notification-triggered navigation without context"
    - "GoRouter path parameters for KYC status route"

key-files:
  created:
    - lib/presentation/screens/kyc/kyc_status_screen.dart
    - lib/presentation/widgets/kyc/status_badge.dart
    - lib/di/notification_providers.dart
  modified:
    - lib/data/datasources/remote/graphql/kyc_graphql_datasource.dart
    - lib/presentation/screens/kyc/kyc_submission_screen.dart
    - lib/presentation/screens/profile/edit_artisan_profile_screen.dart
    - lib/services/notification_service.dart
    - lib/di/nav_providers.dart
    - lib/app.dart
    - pubspec.yaml

# Verification
subscription:
  - subscribeKycStatus returns Stream<KycDocument>
  - WebSocketLink configured with auth headers
  - Parses responses via KycDocumentModel.fromJson().toDomain()
  - flutter analyze passes

fcm:
  - NotificationService.initialize() sets up foreground/tap handlers
  - FCM token stored in profiles table on login and refresh
  - Foreground messages show snackbar with "Voir" action
  - Notification taps navigate to /kyc-status/:artisanId
  - navigatorKey wired to GoRouter for context-free navigation

navigation:
  - Profile edit → KYC submission (after save)
  - KYC submission → KYC status (after submit, pushReplacement)
  - KYC status (rejected) → KYC submission (resubmit, pushReplacement)
  - KYC status (approved) → /home (pushReplacementNamed)
  - /kyc-status/:artisanId route added to GoRouter

# Issues encountered
- graphql_flutter not a direct dependency — added to pubspec.yaml
- NetworkException name conflict between project and graphql_flutter — resolved with aliased import
- MaterialApp.router doesn't accept navigatorKey when using routerConfig — moved to GoRouter
- GoRouterState uses pathParameters not arguments — updated route to use path parameter
