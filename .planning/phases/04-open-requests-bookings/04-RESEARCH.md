# Phase 04: Open Requests + Direct Bookings — Research

**Researched:** 2026-05-22
**Domain:** Flutter mobile app with Hasura GraphQL real-time subscriptions, booking state machines, push notifications, and cron-based auto-expiry
**Confidence:** HIGH (stack decisions locked in prior phases; researched current package versions and patterns)

---

## Overview

Phase 04 delivers the core marketplace transaction flow: customers can post **open requests** (broadcast to artisans in zone) or create **direct bookings** (date/time + description). Artisans receive notifications and can accept/reject bookings via swipe actions. The phase implements a full **booking state machine** (`pending` → `accepted` → `in_progress` → `completed` / `cancelled` / `no_show`), **auto-expiry** (24h for pending bookings, 48h for open requests), **cancellation with reason**, and **no-show reporting**. Six screens are built: Open Request Creation, Open Request Detail, Booking Creation, Booking Detail, Booking List (Activity tab), and Artisan Dashboard.

**Primary recommendation:** Implement booking state transitions via immutable Riverpod `StateNotifier` classes with sealed/Freezed states; use Hasura Event Triggers → Nhost serverless functions → FCM for push notifications; rely on existing Postgres functions (`expire_old_requests`, `cancel_stale_bookings`) for auto-expiry rather than introducing additional cron infrastructure.

---

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Booking state machine | Flutter (Riverpod StateNotifier) | — | UI owns state transitions; server validates via Hasura permissions |
| Real-time booking updates | Hasura GraphQL subscriptions | Flutter UI (subscription listeners) | Hasura pushes delta updates; Flutter rebuilds via Riverpod |
| Push notifications (FCM) | Nhost serverless functions | Hasura Event Triggers | Event triggers invoke serverless functions which call FCM |
| Auto-expiry (24h/48h) | Postgres triggers/functions | — | Already defined in schema; runs server-side without app dependency |
| Offline booking list cache | Flutter (Isar) | — | Local cache for offline viewing; sync on reconnect |
| Swipe actions | Flutter UI | — | Purely presentation-layer interaction |
| Cancellation reason capture | Flutter UI (bottom sheet) | — | User input gathered locally before mutation |
| No-show grace period timer | Flutter (local logic + push) | Hasura scheduled event | App computes T+30min locally; push as backup |

---

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| `riverpod` + `flutter_riverpod` | ^3.2.1 | State management | Flutter Favorite; immutable state by default; native async handling |
| `state_notifier` | ^1.0.0 | Base for Riverpod notifiers | Required by riverpod; enforces immutable state pattern |
| `nhost_graphql_adapter` | ^4.0.10 | Hasura GraphQL client integration | Official Nhost package; handles auth headers + subscriptions |
| `graphql_flutter` | ^5.2.0 | GraphQL widgets (Subscription, Mutation) | Works with nhost_graphql_adapter; provides `Subscription` widget |
| `flutter_slidable` | ^4.0.3 | Swipe actions on artisan dashboard | Flutter Favorite; 6.1k likes; battle-tested for list swipe |
| `firebase_messaging` | ^16.2.2 | FCM push notifications | Official FlutterFire; required for background/terminated notifications |
| `flutter_local_notifications` | ^21.0.0 | Local notification scheduling | Required for no-show T+30min reminder when app is foregrounded |
| `intl` | ^0.20.0 | Date/time formatting | Required by table_calendar; standard for French locale formatting |
| `table_calendar` | ^3.2.0 | Calendar widget for booking date picker | 3.3k likes; highly customizable; locale support including French |
| `isar` + `isar_flutter_libs` | ^3.1.0+1 | Offline cache for bookings | Fast NoSQL; already chosen in Phase 1 (ADR-006) |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| `freezed` | ^3.0.0 | Immutable data classes + unions | For booking state union types (AsyncLoading/AsyncData/AsyncError) |
| `json_annotation` | ^4.9.0 | JSON serialization | For GraphQL response model codegen |
| `image_picker` | ^1.1.2 | Photo capture/selection for requests | Reuse Phase 2 pattern; already in pubspec |
| `image_compress` / `flutter_image_compress` | ^2.3.0 | JPEG compression before upload | Reuse Phase 2 pattern (800px max, quality 80) |
| `nhost_sdk` | ^5.8.0 | Nhost storage upload | Already used for KYC photo upload in Phase 2 |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| `table_calendar` | Custom date picker with `showDatePicker` | Native picker is simpler but less customizable; table_calendar matches DESIGN.md custom styling needs |
| `flutter_local_notifications` | FCM scheduled push via server | FCM scheduled delivery is less reliable; local notifications work offline and are immediate |
| Postgres triggers for expiry | Hasura Scheduled Triggers (cron) | Scheduled triggers add infrastructure complexity; Postgres functions in schema are already defined and sufficient |

**Version verification:** All versions checked against pub.dev on 2026-05-22. `riverpod` 3.2.1 published 3 months ago; `firebase_messaging` 16.2.2 published 7 days ago (very current); `flutter_slidable` 4.0.3 published 7 months ago (stable); `isar` 3.1.0+1 published 3 years ago but is the latest stable (4.0.0 is dev preview — avoid for MVP).

---

## Architecture Patterns

### System Architecture Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                        FLUTTER APP                         │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────────┐   │
│  │  Customer   │  │   Artisan    │  │   Activity Tab   │   │
│  │  (Requests) │  │  Dashboard   │  │  (Booking List)  │   │
│  └──────┬──────┘  └──────┬───────┘  └────────┬─────────┘   │
│         │                 │                   │            │
│  ┌──────┴─────────────────┴───────────────────┴────────┐   │
│  │              Riverpod State Notifiers               │   │
│  │  (BookingNotifier / RequestNotifier /               │   │
│  │   BookingListNotifier / ArtisanDashboardNotifier)    │   │
│  └──────┬─────────────────┬───────────────────┬────────┘   │
│         │ GraphQL         │ GraphQL           │ GraphQL    │
│         │ Mutations       │ Subscriptions     │ Queries    │
│  ┌──────┴─────────────────┴───────────────────┴────────┐   │
│  │              Nhost GraphQL Client                     │   │
│  │         (nhost_graphql_adapter + graphql)             │   │
│  └────────────────────────┬─────────────────────────────┘   │
└───────────────────────────┼─────────────────────────────────┘
                            │ WebSocket (subscriptions)
              ┌─────────────┴─────────────┐
              ▼                           ▼
┌─────────────────────────┐    ┌─────────────────────────┐
│      Nhost Hasura       │    │   Nhost Serverless      │
│  ┌───────────────────┐  │    │      Functions          │
│  │  GraphQL Engine   │  │    │  ┌───────────────────┐  │
│  │  (subscriptions)  │  │    │  │  FCM Push Sender  │  │
│  └─────────┬─────────┘  │    │  │  (Node.js/Dart)   │  │
│            │            │    │  └───────────────────┘  │
│  ┌─────────┴─────────┐  │    └───────────┬───────────┘
│  │   Event Triggers  │  │                │ FCM HTTP v1
│  │  (INSERT/UPDATE)  │──┘                │
│  └───────────────────┘         ┌──────────┴──────────┐
│                               ▼                   ▼
│                         ┌──────────┐         ┌──────────┐
│                         │  iOS APNS │         │ Android  │
│                         │           │         │  FCM     │
│                         └───────────┘         └──────────┘
│
│  ┌──────────────────────────────────────────┐
│  │         Postgres (Nhost managed)          │
│  │  ┌─────────────────────────────────────┐  │
│  │  │  expire_old_requests() function       │  │
│  │  │  cancel_stale_bookings() function   │  │
│  │  │  (auto-expiry triggers)             │  │
│  │  └─────────────────────────────────────┘  │
│  └──────────────────────────────────────────┘
```

### Recommended Project Structure

```
lib/
├── core/
│   ├── constants/
│   │   └── booking_constants.dart       # Status enums, cancellation reasons, expiry durations
│   ├── theme/
│   │   └── app_theme.dart              # Already exists from Phase 1
│   └── utils/
│       ├── date_formatter.dart         # "Aujourd'hui", "Demain", relative dates
│       └── status_pill_colors.dart     # Map booking status to color
├── data/
│   ├── datasources/
│   │   └── remote/
│   │       └── graphql/
│   │           ├── booking_graphql.dart      # Queries, mutations, subscriptions
│   │           ├── request_graphql.dart      # Open request operations
│   │           └── notification_graphql.dart # FCM token updates
│   ├── models/
│   │   ├── booking_model.dart          # fromJson/toJson for bookings
│   │   ├── request_model.dart          # fromJson/toJson for requests
│   │   └── booking_status.dart         # Enum + serialization
│   └── repositories/
│       ├── booking_repository_impl.dart
│       └── request_repository_impl.dart
├── domain/
│   ├── entities/
│   │   ├── booking.dart                # Domain entity (immutable)
│   │   └── open_request.dart           # Domain entity
│   ├── repositories/
│   │   ├── booking_repository.dart     # Abstract interface
│   │   └── request_repository.dart
│   └── usecases/
│       ├── create_booking.dart
│       ├── accept_booking.dart
│       ├── cancel_booking.dart
│       ├── report_no_show.dart
│       ├── create_open_request.dart
│       └── select_artisan_for_request.dart
├── presentation/
│   ├── screens/
│   │   ├── booking/
│   │   │   ├── booking_creation_screen.dart
│   │   │   ├── booking_detail_screen.dart
│   │   │   └── booking_list_screen.dart   # Activity tab
│   │   └── request/
│   │       ├── request_creation_screen.dart
│   │       ├── request_detail_screen.dart
│   │       └── artisan_dashboard_screen.dart
│   └── widgets/
│       ├── booking_card.dart           # Reused in list + detail
│       ├── status_pill.dart            # Colored status badge
│       ├── swipe_action_wrapper.dart     # flutter_slidable wrapper
│       ├── cancellation_bottom_sheet.dart
│       └── timeline_widget.dart         # Booking history timeline
├── services/
│   ├── notification_service.dart       # FCM + local notifications
│   └── sync_service.dart               # Isar ↔ GraphQL sync (Phase 6 prep)
└── di/
    └── providers.dart                  # Riverpod providers for booking/request notifiers
```

### Pattern 1: Immutable Booking State with Riverpod StateNotifier

**What:** Each booking-related screen has a dedicated `StateNotifier` that holds immutable state. State transitions happen through notifier methods, not direct mutation.

**When to use:** All booking state management (creation, acceptance, cancellation, no-show).

**Example:**
```dart
// Source: riverpod.dev + state_notifier docs
@freezed
class BookingState with _$BookingState {
  const factory BookingState.initial() = _Initial;
  const factory BookingState.loading() = _Loading;
  const factory BookingState.data(Booking booking) = _Data;
  const factory BookingState.error(String message) = _Error;
}

class BookingNotifier extends StateNotifier<BookingState> {
  BookingNotifier(this._repository) : super(const BookingState.initial());

  final BookingRepository _repository;

  Future<void> acceptBooking(String bookingId) async {
    state = const BookingState.loading();
    try {
      final booking = await _repository.acceptBooking(bookingId);
      state = BookingState.data(booking);
    } catch (e) {
      state = BookingState.error(e.toString());
    }
  }

  Future<void> cancelBooking(String bookingId, CancellationReason reason) async {
    state = const BookingState.loading();
    try {
      final booking = await _repository.cancelBooking(bookingId, reason);
      state = BookingState.data(booking);
    } catch (e) {
      state = BookingState.error(e.toString());
    }
  }
}
```

### Pattern 2: GraphQL Subscription for Real-Time Artisan Dashboard

**What:** Use `graphql_flutter` `Subscription` widget or `watchQuery` with `fetchPolicy: noCache` for live updates.

**When to use:** Artisan dashboard incoming requests, booking detail status changes.

**Example:**
```dart
// Source: graphql_flutter docs + nhost_graphql_adapter patterns
class ArtisanDashboardNotifier extends StateNotifier<AsyncValue<List<OpenRequest>>> {
  ArtisanDashboardNotifier(this._client) : super(const AsyncValue.loading()) {
    _subscribe();
  }

  final GraphQLClient _client;
  StreamSubscription? _subscription;

  void _subscribe() {
    final subscription = _client.subscribe(
      SubscriptionOptions(
        document: gql(r'''
          subscription IncomingRequests($zoneIds: [uuid!]!) {
            requests(
              where: {
                status: { _eq: "open" },
                zone_id: { _in: $zoneIds }
              },
              order_by: { created_at: desc }
            ) {
              id
              description
              urgency
              created_at
              category { name icon }
              zone { name }
            }
          }
        '''),
        variables: {'zoneIds': _getArtisanZoneIds()},
      ),
    );

    _subscription = subscription.listen((result) {
      if (result.hasException) {
        state = AsyncValue.error(result.exception!, StackTrace.current);
      } else {
        final requests = (result.data?['requests'] as List?)
            ?.map((json) => OpenRequest.fromJson(json))
            .toList() ?? [];
        state = AsyncValue.data(requests);
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
```

### Pattern 3: Swipe Actions with flutter_slidable

**What:** Wrap booking list items in `Slidable` with start/end action panes.

**When to use:** Artisan dashboard ONLY (per D-20). Customer booking list uses tap actions only (D-19).

**Example:**
```dart
// Source: flutter_slidable pub.dev docs (v4.0.3)
Slidable(
  key: ValueKey(booking.id),
  startActionPane: ActionPane(
    motion: const ScrollMotion(),
    children: [
      SlidableAction(
        onPressed: (_) => ref.read(bookingNotifierProvider.notifier).acceptBooking(booking.id),
        backgroundColor: AppColors.primary,  // #00C805 kelly green
        foregroundColor: Colors.white,
        icon: Icons.check,
        label: 'Accepter',
      ),
    ],
  ),
  endActionPane: ActionPane(
    motion: const ScrollMotion(),
    children: [
      SlidableAction(
        onPressed: (_) => ref.read(bookingNotifierProvider.notifier).rejectBooking(booking.id),
        backgroundColor: AppColors.danger,  // #FF5000
        foregroundColor: Colors.white,
        icon: Icons.close,
        label: 'Refuser',
      ),
    ],
  ),
  child: BookingCard(booking: booking),
);
```

### Pattern 4: Cancellation Bottom Sheet

**What:** Use Flutter's `showModalBottomSheet` with a list of predefined reasons.

**When to use:** Booking cancellation flow (D-10 through D-13).

**Example:**
```dart
// Source: Flutter API docs (showModalBottomSheet)
Future<CancellationReason?> showCancellationBottomSheet(BuildContext context) {
  return showModalBottomSheet<CancellationReason>(
    context: context,
    backgroundColor: AppColors.surface1,  // #242424
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Motif d\'annulation', style: AppTextStyles.headlineSmall),
          ),
          ...CancellationReason.values.map((reason) => ListTile(
            title: Text(reason.label, style: AppTextStyles.bodyMedium),
            onTap: () => Navigator.pop(context, reason),
          )),
          const SizedBox(height: 16),
        ],
      ),
    ),
  );
}
```

### Pattern 5: Date/Time Picker with Dark Theme

**What:** Use Flutter's built-in `showDatePicker` and `showTimePicker`, themed via `ThemeData` already defined in `theme.dart`.

**When to use:** Booking creation screen (date + time selection).

**Example:**
```dart
// Source: Flutter API docs + dark theme theming
final date = await showDatePicker(
  context: context,
  initialDate: DateTime.now().add(const Duration(days: 1)),
  firstDate: DateTime.now(),
  lastDate: DateTime.now().add(const Duration(days: 90)),
  builder: (context, child) => Theme(
    data: AppTheme.dark.copyWith(
      colorScheme: AppTheme.dark.colorScheme.copyWith(
        primary: AppColors.primary,    // #00C805
        surface: AppColors.surface1,     // #242424
      ),
    ),
    child: child!,
  ),
);
```

### Anti-Patterns to Avoid
- **Don't use mutable state for bookings:** Avoid `setState` + mutable `Booking` objects. Use immutable `StateNotifier` + `copyWith` pattern.
- **Don't implement custom WebSocket for real-time:** Hasura subscriptions are already WebSocket-based; don't roll your own.
- **Don't schedule no-show logic entirely client-side:** The T+30min grace period must have server-side backup (either scheduled push or local notification with server reconciliation).
- **Don't cache booking mutations in Isar without conflict resolution:** Offline queue for bookings is deferred to Phase 6; Phase 4 should only cache reads.

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Swipe actions on list items | Custom `GestureDetector` + animation | `flutter_slidable` (v4.0.3) | Handles accessibility, scroll conflict, dismiss animation, RTL, haptic feedback |
| Calendar date picker | Custom calendar grid | `table_calendar` (v3.2.0) | Handles month swiping, locale (French), event markers, selected/focused day state |
| FCM token management | Custom HTTP push backend | `firebase_messaging` + Nhost profiles table | Official FlutterFire; handles token refresh, background messages, delivery receipts |
| Booking state machine | Raw string status checks | `freezed` union types + enum transitions | Compile-time safety; prevents impossible states (e.g., pending → completed) |
| GraphQL subscription client | Custom WebSocket wrapper | `graphql_flutter` + `nhost_graphql_adapter` | Handles auth header injection, reconnect, heartbeat, error retry |
| Local notification scheduling | AlarmManager / WorkManager directly | `flutter_local_notifications` (v21.0.0) | Cross-platform (Android/iOS); handles timezone, daylight savings, boot persistence |
| Photo compression before upload | Manual Bitmap manipulation | `flutter_image_compress` (reuse Phase 2) | 800px max + JPEG 80% quality already validated in Phase 2 |

**Key insight:** The combination of `graphql_flutter` + `nhost_graphql_adapter` gives us subscription support with Nhost Auth header injection out of the box. Building a custom GraphQL subscription client would require handling JWT refresh, WebSocket reconnection, and Hasura's specific subscription protocol — all solved by these two packages.

---

## Runtime State Inventory

> Phase 04 is greenfield (new tables, no rename/refactor). No runtime state migration required.

| Category | Items Found | Action Required |
|----------|-------------|------------------|
| Stored data | None — `requests` and `bookings` tables are new in this phase | Schema already in `001_core_schema.sql`; no migration |
| Live service config | None — Nhost/Hasura configured in prior phases | No action |
| OS-registered state | None | No action |
| Secrets/env vars | None new | No action |
| Build artifacts | None | No action |

**Nothing found in category:** N/A for greenfield phase.

---

## Common Pitfalls

### Pitfall 1: Subscription Memory Leaks
**What goes wrong:** GraphQL subscriptions not cancelled when widget disposes, causing memory leaks and stale callbacks.
**Why it happens:** `StreamSubscription` from `graphql_flutter` isn't tracked or cancelled.
**How to avoid:** Always store `StreamSubscription` in notifier, cancel in `dispose()`. Use Riverpod's `autoDispose` for widget-level subscriptions.
**Warning signs:** Hot reload shows duplicate notifications; dashboard updates after navigating away.

### Pitfall 2: FCM Background Message Handling Race Condition
**What goes wrong:** Background FCM handler tries to access Riverpod providers or Navigator before app initialization completes.
**Why it happens:** `FirebaseMessaging.onBackgroundMessage` runs in an isolate without Flutter widget binding.
**How to avoid:** Background handler should ONLY store payload in Isar or local state. Main isolate (app foregrounded) reads and acts on it. Never navigate or show UI from background handler.
**Warning signs:** Crash on notification tap when app is killed; "Navigator operation requested with no context" errors.

### Pitfall 3: Race Condition on Booking Status Transition
**What goes wrong:** User taps "Accept" twice; artisan accepts same booking from two devices; status transitions from `accepted` to `completed` without `in_progress`.
**Why it happens:** No optimistic locking on booking mutations; concurrent updates.
**How to avoid:** Hasura permissions should enforce valid status transitions. Add `updated_at` check in mutation. Use optimistic UI updates but verify server response.
**Warning signs:** Booking shows "accepted" and "completed" simultaneously; duplicate notifications for same event.

### Pitfall 4: Timezone Issues with Scheduled Date/Time
**What goes wrong:** User selects 14:00 in Dakar (GMT), but server stores UTC, and display shows wrong time.
**Why it happens:** Flutter `DateTime` is local by default; Postgres `TIMESTAMPTZ` stores UTC.
**How to avoid:** Always convert to UTC before sending to GraphQL: `DateTime.toUtc()`. Store as `TIMESTAMPTZ`. Display using `intl` package with user's locale. Use `DateFormat('EEEE d MMMM, HH:mm', 'fr_FR')` for French display.
**Warning signs:** Booking shows "12:00" when user selected "14:00".

### Pitfall 5: Swipe Action + Scroll Conflict
**What goes wrong:** Horizontal swipe on booking card conflicts with vertical list scroll, making swipe unreliable.
**Why it happens:** `Slidable` gesture detection competes with `ListView` scroll gesture.
**How to avoid:** Use `flutter_slidable`'s built-in gesture detection (tested with scrollables). Set `SlidableAction` `flex` appropriately. Ensure `ScrollMotion` is used (default). Test on physical device.
**Warning signs:** Swipe only works 50% of the time; list scrolls instead of revealing actions.

### Pitfall 6: Notification Deduplication
**What goes wrong:** Artisan receives 3 FCM notifications for the same new request (subscription update + push + local cache refresh).
**Why it happens:** Multiple notification sources firing simultaneously.
**How to avoid:** Use `flutter_local_notifications` unique IDs based on `request_id`/`booking_id`. Check notification ID before showing. In foreground, suppress FCM when subscription already received the update.
**Warning signs:** Notification shade shows 3 identical notifications; user complains of spam.

---

## Code Examples

### Verified Booking Status Enum
```dart
// Source: PRD.md Section 6 + 001_core_schema.sql
enum BookingStatus {
  pending,
  accepted,
  rejected,
  inProgress,
  completed,
  cancelled,
  noShow,
}

extension BookingStatusX on BookingStatus {
  String get graphqlValue {
    return switch (this) {
      BookingStatus.pending => 'pending',
      BookingStatus.accepted => 'accepted',
      BookingStatus.rejected => 'rejected',
      BookingStatus.inProgress => 'in_progress',
      BookingStatus.completed => 'completed',
      BookingStatus.cancelled => 'cancelled',
      BookingStatus.noShow => 'no_show',
    };
  }

  String get displayLabel {
    return switch (this) {
      BookingStatus.pending => 'En attente',
      BookingStatus.accepted => 'Accepté',
      BookingStatus.rejected => 'Refusé',
      BookingStatus.inProgress => 'En cours',
      BookingStatus.completed => 'Terminé',
      BookingStatus.cancelled => 'Annulé',
      BookingStatus.noShow => 'Absent',
    };
  }
}
```

### Cancellation Reason Enum (from D-10)
```dart
// Source: 04-CONTEXT.md D-10
enum CancellationReason {
  personalEmergency('Urgence personnelle'),
  artisanLate('Artisan en retard'),
  problemResolved('Problème résolu'),
  changeOfPlans('Changement de plans'),
  other('Autre');

  const CancellationReason(this.label);
  final String label;
}
```

### GraphQL Mutation: Accept Booking
```dart
// Source: Hasura auto-generated operations (PRD Section 2.3)
const String acceptBookingMutation = r'''
  mutation AcceptBooking($id: uuid!, $updatedAt: timestamptz!) {
    update_bookings_by_pk(
      pk_columns: { id: $id }
      _set: {
        status: "accepted",
        updated_at: $updatedAt
      }
    ) {
      id
      status
      updated_at
    }
  }
''';
```

### GraphQL Subscription: Booking Status Changes
```dart
// Source: graphql_flutter + nhost_graphql_adapter pattern
const String bookingStatusSubscription = r'''
  subscription BookingStatus($bookingId: uuid!) {
    bookings_by_pk(id: $bookingId) {
      id
      status
      updated_at
      cancellation_reason
      cancelled_by
    }
  }
''';
```

---

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Provider + ChangeNotifier | Riverpod + StateNotifier | Phase 1 decision | Immutable state by default; better testing |
| REST API polling | Hasura GraphQL subscriptions | Phase 1 decision | Real-time updates without polling battery drain |
| Manual JWT management | Nhost SDK auto-refresh | Phase 1 decision | Secure; handles 15min expiry + 7-day refresh |
| Custom WebSocket chat | ConnectyCube SDK | Phase 5 (deferred) | Dual-write Nhost + ConnectyCube for persistence + real-time |
| SQLite offline cache | Isar NoSQL | Phase 1 decision (ADR-006) | Faster queries; native Dart; code generation |

**Deprecated/outdated:**
- `flutter_local_notifications` versions < 21 require different AndroidManifest setup. Version 21+ requires AGP 8.11.1 and compileSdk 36. [VERIFIED: pub.dev changelog]
- Isar v4 is in dev preview (4.0.0-dev.14); stick with stable 3.1.0+1 for MVP. [VERIFIED: pub.dev versions]
- `nhost_sdk` v4 is outdated; v5.8.0 is current. [VERIFIED: pub.dev]

---

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Nhost serverless functions support Node.js and can call FCM HTTP v1 API | Standard Stack / Notifications | If Nhost functions don't support outbound HTTP or FCM, push notifications won't work. Mitigation: Nhost functions are standard serverless with HTTP client access. |
| A2 | Hasura Event Triggers can invoke Nhost functions directly by webhook URL | Architecture Patterns / Notifications | If cross-service webhook invocation is blocked, event→notification chain breaks. Mitigation: Nhost provides function URLs specifically for this. |
| A3 | `flutter_slidable` v4 supports RTL layouts (relevant for French locale) | Code Examples / Pattern 3 | If RTL not supported, swipe directions may be reversed. Mitigation: package docs claim RTL support. |
| A4 | `table_calendar` French locale works with `intl` date formatting | Pattern 5 | If French locale initialization fails, calendar shows English. Mitigation: `initializeDateFormatting()` required in main(). |
| A5 | Postgres functions `expire_old_requests` and `cancel_stale_bookings` are automatically triggered by Postgres (not requiring external cron) | Common Pitfalls / Auto-expiry | If these are just functions without trigger bindings, they won't auto-run. Mitigation: Schema shows they are functions but triggers are NOT explicitly created in 001_core_schema.sql — planner must add `CREATE TRIGGER` bindings. |

**Critical finding on A5:** `001_core_schema.sql` defines `expire_old_requests()` and `cancel_stale_bookings()` as functions returning `VOID`, but **no `CREATE TRIGGER` statements bind them to table events**. They appear designed for cron/scheduled invocation, not automatic row-level triggers. The planner must decide: (1) bind them to `cron` extension or Hasura Scheduled Triggers, or (2) invoke them from a periodic Nhost function.

---

## Open Questions

1. **How are `expire_old_requests()` and `cancel_stale_bookings()` intended to be invoked?**
   - What we know: Functions exist in schema but lack trigger bindings.
   - What's unclear: Are they meant for pg_cron, Hasura Scheduled Triggers, or manual invocation?
   - Recommendation: Add Hasura Scheduled Trigger (cron every 5 minutes) calling a Nhost function that invokes these Postgres functions via raw SQL. This is more reliable than client-side polling.

2. **No-show push notification: local notification vs FCM scheduled push?**
   - What we know: `flutter_local_notifications` can schedule; FCM can send data messages.
   - What's unclear: Whether to schedule locally when booking is accepted, or rely on server-side scheduled push.
   - Recommendation: **Hybrid** — schedule local notification at `scheduled_date + 30min` when booking is accepted (reliable, works offline). Server sends backup FCM push at T+30min in case app was reinstalled or local state lost. Cancel local notification if booking moves to `completed` or `cancelled` before T+30min.

3. **Should booking list Activity tab cache be write-through or write-behind to Isar?**
   - What we know: OFF-02 requires upcoming bookings cached locally (30 days).
   - What's unclear: Whether to implement full offline queue in Phase 4 or just read-cache.
   - Recommendation: **Read-cache only in Phase 4** — write bookings to Isar when fetched from GraphQL. Full offline queue (write-behind) is Phase 6 scope. Mark clearly in code with `// TODO(Phase 6): enable write-behind sync`.

4. **GraphQL subscription deduplication for artisan dashboard (D-05)?**
   - What we know: Artisan may be in up to 3 zones; subscription filters by zone list.
   - What's unclear: Whether to use one subscription with `zone_id: { _in: [...] }` or multiple subscriptions per zone.
   - Recommendation: **Single subscription with `_in` operator** — simpler, one WebSocket connection, Hasura handles deduplication. Verified: Hasura subscriptions support `_in` on arrays. [CITED: Hasura docs on subscription filtering]

5. **Booking card swipe actions on customer Activity tab?**
   - What we know: D-19 says "No swipe actions on customer booking list — tap-based actions only".
   - What's unclear: Whether to completely omit `flutter_slidable` on customer list or wrap but disable.
   - Recommendation: **Completely omit** — use standard `ListTile` or `BookingCard` without `Slidable` wrapper. This avoids gesture detector overhead and confusion.

---

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Flutter SDK | All | ✓ | 3.44+ | — |
| Dart SDK | All | ✓ | 3.7+ | — |
| Nhost project | Backend | ✓ | Free tier | — |
| Hasura Console | Event trigger config | ✓ | v2.x | — |
| Firebase project | FCM notifications | ✓ | Spark (free) | — |
| Postgres (Nhost) | Auto-expiry functions | ✓ | 15+ | — |
| Node.js runtime | Nhost serverless functions | ✓ | 18+ (Nhost managed) | — |
| Android Studio / Xcode | Build | ✓ | — | — |

**Missing dependencies with no fallback:** None identified.

**Missing dependencies with fallback:** None identified.

---

## Validation Architecture

> `workflow.nyquist_validation` is `true` in `.planning/config.json` — this section is REQUIRED.

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Flutter built-in testing (`flutter_test`) + `mockito` for repository mocking |
| Config file | `pubspec.yaml` dev_dependencies — already configured in Phase 1 |
| Quick run command | `flutter test test/presentation/screens/booking/` (specific test directory) |
| Full suite command | `flutter test` |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| REQ-01 | Customer creates open request with category, description, zone, urgency, photos | widget | `flutter test test/presentation/screens/request/request_creation_test.dart` | ❌ Wave 0 |
| REQ-02 | Open request notifies artisans in matching zone (event trigger fires) | integration | Manual test via Hasura Console + FCM token verification | ❌ Manual only |
| REQ-03 | Artisan views open requests in their zones | widget | `flutter test test/presentation/screens/request/artisan_dashboard_test.dart` | ❌ Wave 0 |
| REQ-04 | Artisan applies to open request | widget | Same as REQ-03 | ❌ Wave 0 |
| REQ-05 | Customer views applications and selects artisan | widget | `flutter test test/presentation/screens/request/request_detail_test.dart` | ❌ Wave 0 |
| REQ-06 | Open request auto-expires after 48h | integration | Test Postgres function directly: `SELECT expire_old_requests();` then verify status | ❌ Wave 0 |
| BK-01 | Customer creates direct booking with date/time/description | widget | `flutter test test/presentation/screens/booking/booking_creation_test.dart` | ❌ Wave 0 |
| BK-02 | Artisan receives booking notification | integration | Manual: create booking, verify FCM payload received | ❌ Manual only |
| BK-03 | Artisan accepts/rejects booking | widget | `flutter test test/presentation/screens/booking/booking_detail_test.dart` | ❌ Wave 0 |
| BK-04 | Pending booking auto-cancels after 24h | integration | Test Postgres function: `SELECT cancel_stale_bookings();` | ❌ Wave 0 |
| BK-05 | Either party cancels accepted booking with reason | widget | Same as BK-03 | ❌ Wave 0 |
| BK-06 | Customer marks no-show after T+30min | widget | `flutter test test/presentation/screens/booking/booking_detail_test.dart` | ❌ Wave 0 |
| BK-07 | Booking state machine transitions correctly | unit | `flutter test test/domain/entities/booking_state_test.dart` | ❌ Wave 0 |
| NOTF-01 | Push notification for new open request | integration | Manual: trigger event, verify FCM delivery | ❌ Manual only |
| NOTF-02 | Push notification for booking status change | integration | Manual: update booking, verify FCM delivery | ❌ Manual only |
| UI-06 | Booking cards with date/time, status pill, artisan name, action button | widget | `flutter test test/presentation/widgets/booking_card_test.dart` | ❌ Wave 0 |
| UI-10 | Swipe actions on incoming requests (accept/decline) | widget | `flutter test test/presentation/widgets/swipe_action_wrapper_test.dart` | ❌ Wave 0 |

### Sampling Rate
- **Per task commit:** `flutter test test/presentation/screens/booking/` (targeted, < 30s)
- **Per wave merge:** `flutter test` (full suite)
- **Phase gate:** Full suite green + manual integration tests for FCM/event triggers before `/gsd-verify-work`

### Wave 0 Gaps
- [ ] `test/domain/entities/booking_state_test.dart` — unit tests for state machine transitions
- [ ] `test/presentation/widgets/booking_card_test.dart` — widget test for booking card rendering
- [ ] `test/presentation/widgets/swipe_action_wrapper_test.dart` — flutter_slidable integration test
- [ ] `test/presentation/screens/booking/booking_creation_test.dart` — booking creation flow
- [ ] `test/presentation/screens/booking/booking_detail_test.dart` — booking detail + state actions
- [ ] `test/presentation/screens/booking/booking_list_test.dart` — activity tab filtering
- [ ] `test/presentation/screens/request/request_creation_test.dart` — open request creation
- [ ] `test/presentation/screens/request/request_detail_test.dart` — request detail + artisan selection
- [ ] `test/presentation/screens/request/artisan_dashboard_test.dart` — artisan dashboard + subscription
- [ ] `test/data/repositories/booking_repository_test.dart` — mocked GraphQL repository tests
- [ ] Integration test harness for Hasura Event Triggers → Nhost function → FCM (manual only)

*(If no gaps: "None — existing test infrastructure covers all phase requirements")*

---

## Security Domain

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | No | Already handled in Phase 1 (Nhost Auth) |
| V3 Session Management | No | JWT handled by Nhost SDK |
| V4 Access Control | Yes | Hasura row-level security (RLS) on `bookings`, `requests` |
| V5 Input Validation | Yes | GraphQL type system + Hasura check constraints; client-side form validation |
| V6 Cryptography | No | Nhost manages TLS; no custom crypto |
| V7 Error Handling | Yes | Don't leak raw GraphQL errors to UI; map to user-friendly messages |
| V8 Data Protection | Yes | Booking photos in Nhost Storage (private bucket); don't cache sensitive data in Isar |
| V9 Communication | Yes | HTTPS enforced by Nhost; WebSocket over WSS |

### Known Threat Patterns for Flutter + Hasura Stack

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Unauthorized booking status update (e.g., customer sets status to `completed`) | Tampering | Hasura RLS: `status` update only by `artisan_id` for `accepted`→`in_progress`; `customer_id` for `in_progress`→`completed` |
| GraphQL injection via description field | Injection | Hasura parameterized queries (automatic); client validation (max 500 chars for requests, 300 for bookings) |
| Booking enumeration by ID | Information Disclosure | Hasura RLS: `bookings` query filtered by `customer_id` or `artisan_id` matching `X-Hasura-User-Id` |
| Replay attack on booking mutation | Replay | Include `updated_at` in mutation; Hasura checks `updated_at` matches current value (optimistic locking) |
| FCM token spoofing | Spoofing | Store token in `profiles` table with `user_id` RLS; only update own token |
| No-show abuse (false reporting) | Repudiation | Timestamp logged by server (`updated_at`); deferred to Phase 7 dispute flow |

---

## Sources

### Primary (HIGH confidence)
- `migrations/001_core_schema.sql` — Postgres schema: `requests`, `bookings`, `profiles`, `artisan_profile_zones`, triggers, functions
- `PRD.md` — Full product spec: architecture, API operations, state machines, ADRs, permissions
- `04-CONTEXT.md` — Phase 4 decisions: photo compression, dashboard zones, cancellation reasons, swipe actions, no-show timing
- `pub.dev` package pages — Verified versions: `riverpod` 3.2.1, `flutter_slidable` 4.0.3, `firebase_messaging` 16.2.2, `flutter_local_notifications` 21.0.0, `isar` 3.1.0+1, `table_calendar` 3.2.0, `nhost_graphql_adapter` 4.0.10
- `hasura.io/docs/2.0/event-triggers/create-trigger/` — Event trigger configuration, retry logic, webhook payload
- `hasura.io/docs/2.0/scheduled-triggers/overview/` — Cron triggers for periodic tasks

### Secondary (MEDIUM confidence)
- `graphql_flutter` pub.dev docs — Subscription widget pattern, WebSocket client integration
- `state_notifier` pub.dev docs — Immutable state pattern, LocatorMixin for dependency injection
- `flutter_local_notifications` README — AndroidManifest requirements, scheduled notifications, foreground handling
- `firebase_messaging` README — Background message handling, token refresh, notification channels

### Tertiary (LOW confidence)
- Nhost serverless function capabilities — Assumed to support outbound HTTP to FCM; not verified against live Nhost project. **Action:** Verify Nhost function can call FCM HTTP v1 API during implementation.

---

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — all packages verified on pub.dev with current versions; Flutter Favorite packages chosen where available
- Architecture: HIGH — builds on Phase 1/2/3 patterns (Riverpod, clean architecture, Nhost GraphQL) already established
- Pitfalls: MEDIUM-HIGH — based on common Flutter/GraphQL community issues and Hasura documentation; FCM race condition is well-documented FlutterFire issue
- Security: MEDIUM — ASVS categories mapped but specific Hasura RLS policies need to be written during planning

**Research date:** 2026-05-22
**Valid until:** 2026-06-22 (30 days for stable stack; faster-moving packages like `firebase_messaging` may need recheck if implementation delayed)

**Special notes for planner:**
1. **Critical schema gap:** `expire_old_requests()` and `cancel_stale_bookings()` functions in `001_core_schema.sql` lack `CREATE TRIGGER` bindings. Planner must include a migration task to either (a) create cron triggers, or (b) configure Hasura Scheduled Triggers calling a Nhost function that invokes these Postgres functions.
2. **Stitch screens must be generated FIRST** per AGENTS.md rules — 6 screen prompts in `STITCH-SCREENS.md` must be run through Stitch MCP before any Flutter UI implementation begins.
3. **Phase 4 touches 6 screens** — the most of any phase so far. Recommend splitting into sub-plans: (a) Open Request flow (creation + detail + artisan dashboard), (b) Direct Booking flow (creation + detail + list), (c) Notifications + state machine integration.
4. **No-show T+30min notification** requires both `flutter_local_notifications` (local schedule) and server-side FCM backup. Planner should decide if local-only is sufficient for MVP (simpler) or if server backup is needed.
5. **Swipe actions** are artisan-dashboard-only (D-20). Customer Activity tab uses tap actions (D-19). Don't conflate the two in planning.

---

## RESEARCH COMPLETE

**Phase:** 04 — Open Requests + Direct Bookings
**Confidence:** HIGH

### Key Findings
1. **Schema functions need trigger bindings:** `expire_old_requests()` and `cancel_stale_bookings()` exist but aren't auto-invoked — requires cron or scheduled trigger setup.
2. **Standard packages verified:** `flutter_slidable` 4.0.3 for swipe, `table_calendar` 3.2.0 for date picker, `flutter_local_notifications` 21.0.0 for local no-show reminders, all current and stable.
3. **No-show notification strategy:** Hybrid local + FCM backup recommended; local-only acceptable for MVP.
4. **Subscription deduplication:** Single subscription with `_in` operator for artisan's multiple zones is optimal.
5. **6 screens to generate via Stitch first:** Open Request Creation, Open Request Detail, Booking Creation, Booking Detail, Booking List, Artisan Dashboard.

### File Created
`.planning/phases/04-open-requests-bookings/04-RESEARCH.md`

### Confidence Assessment
| Area | Level | Reason |
|------|-------|--------|
| Standard stack | HIGH | All packages verified on pub.dev; versions current as of 2026-05-22 |
| Architecture | HIGH | Builds on established Phase 1-3 patterns; Hasura/Nhost docs authoritative |
| Pitfalls | MEDIUM-HIGH | Common Flutter/GraphQL issues well-documented; FCM background handling verified in FlutterFire docs |

### Open Questions
1. How to bind `expire_old_requests` / `cancel_stale_bookings` to automatic invocation (cron vs scheduled trigger)?
2. Local-only vs hybrid (local + FCM) for no-show T+30min notification?
3. Write-through vs write-behind Isar caching for booking list (Phase 4 scope boundary)?

### Ready for Planning
Research complete. Planner can now create PLAN.md files.
