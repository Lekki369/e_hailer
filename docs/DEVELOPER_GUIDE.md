# Developer Guide & Template Reference

This guide explains how to use **e-Hailer** as a reference boilerplate or starter template for future Flutter & Firebase applications.

---

## Learn the codebase

e-Hailer combines two delivery flows. Express delivery matches a driver for
point-to-point service. Consignment adds parcel dimensions, billable weight, a
waybill, and hub dispatch. The project took those workflows from ideas in
courierManagementSystem and myoga. Deliverzler informed how the code is organized
by feature, with pure Dart business rules at the center.

Antigravity's later decisions turned that structure into a learning template.
Riverpod passes dependencies and manages reactive state. Equatable gives
domain values predictable equality. Manual mapping makes it clear which fields
cross an API boundary. OpenStreetMap and OSRM provide maps and routing. A
handover PIN models proof of delivery.

### First lesson — Follow one HTTP request

Start the demo using the [README](../README.md#run-the-b2-tracking-lesson).
Follow these files as you submit `DEMO-1001`.

1. [Entry point](../lib/main_mock.dart) and [router](../lib/core/routing/app_router.dart).
   `ProviderScope` owns demo dependencies. The router selects the first screen.
   Compare this startup with [the original entry point](../lib/main.dart), where
   Firebase has to initialize before the authenticated app starts.
2. [Screen](../lib/features/delivery/presentation/screens/mock_tracking_screen.dart).
   The form validates the waybill and submits the normalized number. The screen
   renders loading, data, or a failure because each state needs a different
   action from the learner.
3. [Providers](../lib/features/delivery/presentation/providers/tracking_providers.dart).
   A family provider identifies the request by waybill. Riverpod disposes the HTTP
   client when its provider is released. Changing the waybill selects a different
   request. Retry invalidates the current lookup.
4. [HTTP adapter](../lib/features/delivery/infrastructure/tracking_remote_service.dart)
   and [domain model](../lib/features/delivery/domain/entities/tracking_result.dart).
   The adapter handles HTTP and translates failures. The domain model represents
   a tracking result using Dart values and the existing delivery status enum.
   The screen consumes the result through `Either.fold`.
5. [Backend handler](https://github.com/Lekki369/e_hailer-backend/blob/main/netlify/functions/tracking.mjs).
   The handler looks up a fictional record and sends JSON. The HTTP contract
   lets Flutter and the backend run, change, and ship from separate repositories.

Read the [adapter tests](../test/features/delivery/infrastructure/tracking_remote_service_test.dart)
and [screen tests](../test/features/delivery/presentation/mock_tracking_screen_test.dart)
as part of the lesson. Change a fixture status in the backend, predict how the
screen will render it, then rerun the lookup. Compare an unknown waybill with
a stopped backend to see why the two errors lead to different actions.

### Continue through the rest of the app

| Topic | Start reading | Design question |
| --- | --- | --- |
| Bootstrap and navigation | [App](../lib/app.dart) and [route registry](../lib/core/routing/app_routes.dart) | Why do routes and app-wide listeners live outside the screens? |
| Auth and roles | [Auth providers](../lib/features/auth/presentation/providers/auth_providers.dart) and [user entity](../lib/features/auth/domain/user_entity.dart) | How does Firebase identity become the signed-in user's role? |
| Booking and pricing | [Express booking](../lib/features/delivery/presentation/screens/express_booking_screen.dart) and [pricing calculator](../lib/features/delivery/domain/services/pricing_calculator.dart) | Where should distance, dimensions, and fare arithmetic be checked? |
| Maps and routing | [Map widget](../lib/features/map/presentation/widgets/osm_map_widget.dart) and [OSRM service](../lib/features/map/infrastructure/osm_routing_service.dart) | Where does the app translate remote route data into values the map can draw? |
| Dispatch and delivery | [Driver dashboard](../lib/features/delivery/presentation/screens/driver_dashboard_screen.dart) and [status transitions](../lib/features/delivery/domain/value_objects/delivery_status.dart) | What state changes are legal, and who confirms each handoff? |
| Notifications and wallets | [Notification service](../lib/features/notification/infrastructure/notification_remote_service.dart) and [wallet service](../lib/features/wallet/infrastructure/wallet_remote_service.dart) | Which events notify users and which update a financial record? |
| Disputes and operations | [Dispute management](../lib/features/delivery/presentation/screens/dispute_management_screen.dart) and [admin dashboard](../lib/features/admin/presentation/screens/admin_dashboard_screen.dart) | How does a support or admin workflow build on delivery state? |

## 1. Quick Start & Prerequisites

### Prerequisites
- **Flutter SDK**: `^3.47` (Dart `^3.13`)
- **Node.js**: `>=18` (optional, for Archify diagram rendering)

### Clone & Bootstrap

Follow the [README](../README.md) to run either the mock tracking lesson or the
historical Firebase app. Use a local configuration file for the historical app.

```sh
flutter pub get
flutter analyze
flutter test
```

---

## 2. Recipe: Adding a New Feature (DDD Pattern)

To add a new feature (e.g., `features/wallet/` or `features/notifications/`), follow the three-tier DDD convention:

### Step 1: Create Domain Entity ([`domain/entities/`](file:///Users/olamilekanawomewe/Desktop/FLUTTER%20PROJECTS/e_hailer/lib/features/))
Create a pure Dart class extending `Equatable`:
```dart
import 'package:equatable/equatable.dart';

class WalletTransaction extends Equatable {
  final String id;
  final double amount;
  final DateTime createdAt;

  const WalletTransaction({
    required this.id,
    required this.amount,
    required this.createdAt,
  });

  WalletTransaction copyWith({String? id, double? amount, DateTime? createdAt}) {
    return WalletTransaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'amount': amount,
    'createdAt': createdAt.toIso8601String(),
  };

  factory WalletTransaction.fromMap(Map<String, dynamic> map, [String? docId]) {
    return WalletTransaction(
      id: docId ?? map['id'] ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      createdAt: DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [id, amount, createdAt];
}
```

### Step 2: Implement Infrastructure Remote Service ([`infrastructure/`](file:///Users/olamilekanawomewe/Desktop/FLUTTER%20PROJECTS/e_hailer/lib/features/))
Use `fpdart`'s `Either<AppFailure, T>` for return types:
```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/domain/failures/app_failure.dart';
import '../../../../core/presentation/utils/fp_framework.dart';

class WalletRemoteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Either<AppFailure, Unit>> topUpWallet(String userId, double amount) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'walletBalance': FieldValue.increment(amount),
      });
      return right(unit);
    } catch (e) {
      return left(ServerFailure(message: 'Top-up failed: $e'));
    }
  }
}
```

### Step 3: Define Riverpod Providers ([`presentation/providers/`](file:///Users/olamilekanawomewe/Desktop/FLUTTER%20PROJECTS/e_hailer/lib/features/))
Expose pure Riverpod providers without code generation:
```dart
import 'package:hooks_riverpod/hooks_riverpod.dart';

final walletRemoteServiceProvider = Provider<WalletRemoteService>((ref) {
  return WalletRemoteService();
});

final walletBalanceStreamProvider = StreamProvider.family<double, String>((ref, userId) {
  return FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .snapshots()
      .map((doc) => (doc.data()?['walletBalance'] as num?)?.toDouble() ?? 0.0);
});
```

### Step 4: Define Feature Route & Screen GoRoute (`presentation/routes/`)
1. Create `lib/features/<feature>/presentation/routes/<feature>_routes.dart`:
```dart
abstract class WalletScreenRoute {
  static const String path = '/wallet';
  static const String name = 'wallet';

  static GoRoute get route => GoRoute(
        path: path,
        name: name,
        builder: (context, state) => const WalletScreen(),
      );
}

abstract class WalletRoutes {
  static const String walletPath = WalletScreenRoute.path;
  static const String walletName = WalletScreenRoute.name;
  static GoRoute get walletRoute => WalletScreenRoute.route;
  static List<GoRoute> get routes => [WalletScreenRoute.route];
}
```
2. Export in [`lib/core/routing/app_routes.dart`](file:///Users/olamilekanawomewe/Desktop/FLUTTER%20PROJECTS/e_hailer/lib/core/routing/app_routes.dart) and register `...WalletRoutes.routes` in [`lib/core/routing/app_router.dart`](file:///Users/olamilekanawomewe/Desktop/FLUTTER%20PROJECTS/e_hailer/lib/core/routing/app_router.dart).
3. Navigate type-safely in the presentation layer:
```dart
context.push(WalletScreenRoute.path);
```

### Step 5: Register Asset Paths in `AppAssets`
If the feature introduces new graphics, icons, or vehicle assets, register them in [`lib/core/presentation/styles/app_assets.dart`](file:///Users/olamilekanawomewe/Desktop/FLUTTER%20PROJECTS/e_hailer/lib/core/presentation/styles/app_assets.dart):
```dart
abstract class WalletAssets {
  static const String cardChip = 'assets/icons/card_chip.svg';
  static const String topUpSuccess = 'assets/images/top_up_success.png';
}
```

---

## 3. Generating Architecture Diagrams with Archify

The project includes an integrated local installation of **Archify** under `.agents/skills/archify/`.

To re-render or update the interactive architecture diagram at any time:
```bash
node .agents/skills/archify/bin/archify.mjs render architecture docs/architecture.json docs/architecture.html
```
Open `docs/architecture.html` in any browser to inspect the interactive nodes, component connections, search, and dark/light modes.

---

## 4. Running Unit & Domain Tests

The application features a zero-codegen unit test suite validating pricing formulas, IATA dimensional metrics, value objects, and serialization:

```bash
# Run all unit tests
flutter test

# Run a specific test suite
flutter test test/features/delivery/domain/pricing_calculator_test.dart
```

### Key Test Coverage
- **`PricingCalculator`**: Base vehicle multiplier rates ($1.0\times$ to $3.5\times$), distance fare calculation ($₦120$/km), volumetric & physical surcharge thresholds ($₦80$/kg over 2.0kg), fragile handling fee ($₦300$), 80/20 driver/platform commission splits, and nearest-10 fare rounding.
- **`ParcelDetails`**: IATA formula $\frac{L \times W \times H}{5000}$, billable weight selection ($\max(\text{Physical}, \text{Volumetric})$), category fallbacks, and serialization.
- **`PricingDetails`**: Payment method mapping, copyWith immutability, and full map serialization.
- **`DeliveryOrder` & `LocationPoint`**: Lifecycle statuses (`isOngoing`, `isCompleted`, `isCancelled`), driver GPS assignment, cancellation audit logging, and handover verification OTP.
- **`UserEntity` & `AppFailure`**: Multi-role support, fleet vehicle attributes, and sealed failure hierarchy.
