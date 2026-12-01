import 'package:e_hailer/core/domain/failures/app_failure.dart';
import 'package:e_hailer/features/delivery/domain/value_objects/delivery_status.dart';
import 'package:e_hailer/features/delivery/infrastructure/tracking_remote_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

TrackingRemoteService serviceWith(MockClientHandler handler) {
  final client = MockClient(handler);
  addTearDown(client.close);
  return TrackingRemoteService(
    client: client,
    baseUrl: 'https://tracking.example',
  );
}

void main() {
  test('normalizes the waybill and maps the API response', () async {
    final service = serviceWith((request) async {
      expect(request.method, 'GET');
      expect(request.url.toString(),
          'https://tracking.example/api/v1/tracking/DEMO-1001');
      return http.Response(
        '{"trackingNumber":"DEMO-1001","status":"inTransit","updatedAt":"2026-10-26T10:30:00Z"}',
        200,
      );
    });

    final reply = await service.lookup(' demo-1001 ');
    final result = reply.getOrElse((failure) => fail(failure.message));
    expect(result.trackingNumber, 'DEMO-1001');
    expect(result.status, DeliveryStatus.inTransit);
    expect(result.updatedAt, DateTime.utc(2026, 10, 26, 10, 30));
  });

  test('maps a missing waybill to an order not found failure', () async {
    final service = serviceWith((request) async => http.Response('{}', 404));
    final reply = await service.lookup('DEMO-9999');
    expect(reply.fold((failure) => failure, (_) => null),
        isA<OrderNotFoundFailure>());
  });

  test('rejects an invalid waybill without calling the API', () async {
    final service = serviceWith((request) async => fail('Unexpected request'));
    final reply = await service.lookup('DEMO--1001');
    expect(
      reply.fold((failure) => failure, (_) => null),
      isA<ServerFailure>().having((failure) => failure.code, 'code', 400),
    );
  });

  test('rejects unknown status values as malformed API data', () async {
    final service = serviceWith(
      (request) async => http.Response(
        '{"trackingNumber":"DEMO-1001","status":"unknown","updatedAt":"2026-10-26T10:30:00Z"}',
        200,
      ),
    );
    final reply = await service.lookup('DEMO-1001');
    expect(reply.fold((failure) => failure, (_) => null), isA<ServerFailure>());
  });

  test('maps a transport exception to a network failure', () async {
    final service =
        serviceWith((request) async => throw http.ClientException('offline'));
    final reply = await service.lookup('DEMO-1001');
    expect(
        reply.fold((failure) => failure, (_) => null), isA<NetworkFailure>());
  });
}
