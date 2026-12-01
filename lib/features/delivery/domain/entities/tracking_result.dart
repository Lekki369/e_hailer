import 'package:equatable/equatable.dart';

import '../value_objects/delivery_status.dart';

class TrackingResult extends Equatable {
  const TrackingResult({
    required this.trackingNumber,
    required this.status,
    required this.updatedAt,
  });

  final String trackingNumber;
  final DeliveryStatus status;
  final DateTime updatedAt;

  static final _waybillPattern = RegExp(r'^[A-Z0-9]+(?:-[A-Z0-9]+)*$');

  static String normalizeNumber(String value) => value.trim().toUpperCase();

  static bool isValidNumber(String value) =>
      value.length <= 32 && _waybillPattern.hasMatch(value);

  factory TrackingResult.fromMap(Map<String, dynamic> map) {
    final number = map['trackingNumber'];
    final status = map['status'];
    final timestamp = map['updatedAt'];
    if (number is! String ||
        !isValidNumber(number) ||
        status is! String ||
        timestamp is! String) {
      throw const FormatException('Invalid tracking result.');
    }

    return TrackingResult(
      trackingNumber: number,
      status: DeliveryStatus.values.byName(status),
      updatedAt: DateTime.parse(timestamp),
    );
  }

  Map<String, dynamic> toMap() => {
        'trackingNumber': trackingNumber,
        'status': status.name,
        'updatedAt': updatedAt.toUtc().toIso8601String(),
      };

  @override
  List<Object?> get props => [trackingNumber, status, updatedAt];
}
