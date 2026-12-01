import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../screens/mock_tracking_screen.dart';

abstract class MockTrackingRoute {
  static GoRoute get route => GoRoute(
        path: AppRoutes.mockTrackingPath,
        name: AppRoutes.mockTrackingName,
        builder: (context, state) => const MockTrackingScreen(),
      );
}
