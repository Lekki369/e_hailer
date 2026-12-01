import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/presentation/styles/app_colors.dart';
import 'core/routing/app_router.dart';

void main() => runApp(const ProviderScope(child: MockTrackingApp()));

class MockTrackingApp extends ConsumerWidget {
  const MockTrackingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
        title: 'e-Hailer',
        theme: ThemeData(colorSchemeSeed: AppColors.primary),
        debugShowCheckedModeBanner: false,
        routerConfig: ref.watch(mockTrackingRouterProvider),
      );
}
