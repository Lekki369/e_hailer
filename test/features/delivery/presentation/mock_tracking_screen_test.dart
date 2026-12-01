import 'dart:async';

import 'package:e_hailer/features/delivery/infrastructure/tracking_remote_service.dart';
import 'package:e_hailer/features/delivery/presentation/providers/tracking_providers.dart';
import 'package:e_hailer/main_mock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

Future<void> openDemo(WidgetTester tester, MockClientHandler handler) async {
  final client = MockClient(handler);
  addTearDown(client.close);
  final service = TrackingRemoteService(
    client: client,
    baseUrl: 'https://tracking.example',
  );
  await tester.pumpWidget(ProviderScope(
    overrides: [trackingRemoteServiceProvider.overrideWithValue(service)],
    child: const MockTrackingApp(),
  ));
  await tester.pumpAndSettle();
}

Future<void> submit(WidgetTester tester, String waybill) async {
  await tester.enterText(find.byType(TextFormField), waybill);
  await tester.tap(find.text('Track parcel'));
  await tester.pump();
}

http.Response delivered() => http.Response(
      '{"trackingNumber":"DEMO-1002","status":"delivered","updatedAt":"2026-10-26T12:00:00Z"}',
      200,
    );

void main() {
  testWidgets('shows loading followed by a tracking result', (tester) async {
    final response = Completer<http.Response>();
    await openDemo(tester, (_) => response.future);
    await submit(tester, 'DEMO-1002');
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    response.complete(delivered());
    await tester.pumpAndSettle();
    expect(find.text('Delivered'), findsOneWidget);
  });

  testWidgets('shows a validation message and a separate not found state', (
    tester,
  ) async {
    var requests = 0;
    await openDemo(tester, (_) async {
      requests++;
      return http.Response('{}', 404);
    });
    await submit(tester, 'DEMO--1001');
    expect(find.text('Enter a valid waybill number.'), findsOneWidget);
    expect(requests, 0);

    await submit(tester, 'DEMO-9999');
    await tester.pumpAndSettle();
    expect(find.text('No parcel found for DEMO-9999.'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    expect(requests, 1);
  });

  testWidgets('can retry a failed request for the same waybill',
      (tester) async {
    var requests = 0;
    await openDemo(tester, (_) async {
      if (++requests == 1) {
        throw http.ClientException('offline');
      }
      return delivered();
    });
    await submit(tester, 'DEMO-1002');
    await tester.pumpAndSettle();
    expect(find.text('Could not reach the tracking API.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Delivered'), findsOneWidget);
    expect(requests, 2);
  });
}
