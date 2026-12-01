import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/domain/failures/app_failure.dart';
import '../../../core/presentation/utils/fp_framework.dart';
import '../domain/entities/tracking_result.dart';

class TrackingRemoteService {
  const TrackingRemoteService({
    required http.Client client,
    required String baseUrl,
  })  : _client = client,
        _baseUrl = baseUrl;

  final http.Client _client;
  final String _baseUrl;

  Future<Either<AppFailure, TrackingResult>> lookup(String waybill) async {
    final number = TrackingResult.normalizeNumber(waybill);
    if (!TrackingResult.isValidNumber(number)) {
      return left(const ServerFailure(
        message: 'Enter a valid waybill number.',
        code: 400,
      ));
    }

    final baseUri = Uri.tryParse(_baseUrl);
    if (baseUri == null ||
        (baseUri.scheme != 'http' && baseUri.scheme != 'https') ||
        baseUri.host.isEmpty ||
        baseUri.hasQuery ||
        baseUri.hasFragment ||
        (baseUri.path.isNotEmpty && baseUri.path != '/')) {
      return left(const ServerFailure(
        message: 'Set MOCK_API_BASE_URL to the tracking API origin.',
      ));
    }

    try {
      final uri =
          baseUri.replace(pathSegments: ['api', 'v1', 'tracking', number]);
      final response =
          await _client.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode == 404) {
        return left(
            OrderNotFoundFailure(message: 'No parcel found for $number.'));
      }
      if (response.statusCode != 200) {
        return left(ServerFailure(
          message: 'The tracking API could not complete the lookup.',
          code: response.statusCode,
        ));
      }

      final data = jsonDecode(response.body);
      if (data is! Map<String, dynamic>) {
        throw const FormatException('Expected a tracking object.');
      }
      return right(TrackingResult.fromMap(data));
    } on TimeoutException {
      return left(
          const NetworkFailure(message: 'The tracking request timed out.'));
    } on http.ClientException {
      return left(
          const NetworkFailure(message: 'Could not reach the tracking API.'));
    } on FormatException {
      return left(const ServerFailure(
          message: 'The tracking API returned invalid data.'));
    } on ArgumentError {
      return left(const ServerFailure(
          message: 'The tracking API returned invalid data.'));
    }
  }
}
