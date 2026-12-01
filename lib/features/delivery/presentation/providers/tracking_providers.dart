import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../../core/domain/failures/app_failure.dart';
import '../../../../core/presentation/utils/fp_framework.dart';
import '../../domain/entities/tracking_result.dart';
import '../../infrastructure/tracking_remote_service.dart';

final trackingRemoteServiceProvider = Provider.autoDispose((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return TrackingRemoteService(
    client: client,
    baseUrl: const String.fromEnvironment(
      'MOCK_API_BASE_URL',
      defaultValue: 'http://localhost:8888',
    ),
  );
});

final trackingLookupProvider = FutureProvider.autoDispose
    .family<Either<AppFailure, TrackingResult>, String>((ref, waybill) {
  return ref.watch(trackingRemoteServiceProvider).lookup(waybill);
});
