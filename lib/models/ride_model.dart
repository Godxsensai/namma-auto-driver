import 'package:latlong2/latlong.dart';

enum RideStatus {
  idle,
  incoming,
  headingToPickup,
  arrivedAtPickup,
  ongoing,
  completed,
}

class RideModel {
  final String id;
  final String customerName;
  final String customerPhone;
  final double customerRating;
  final LatLng pickupLatLng;
  final String pickupAddress;
  final LatLng dropLatLng;
  final String dropAddress;
  final double distanceKm;
  final int etaMinutes;
  final double estimatedFare;
  final String otp;
  final String paymentMode; // 'Cash' or 'UPI'
  final DateTime createdAt;
  final int waitingSeconds;

  const RideModel({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.customerRating,
    required this.pickupLatLng,
    required this.pickupAddress,
    required this.dropLatLng,
    required this.dropAddress,
    required this.distanceKm,
    required this.etaMinutes,
    required this.estimatedFare,
    required this.otp,
    required this.paymentMode,
    required this.createdAt,
    this.waitingSeconds = 0,
  });

  RideModel copyWith({
    double? distanceKm,
    int? etaMinutes,
    double? estimatedFare,
    int? waitingSeconds,
  }) {
    return RideModel(
      id: id,
      customerName: customerName,
      customerPhone: customerPhone,
      customerRating: customerRating,
      pickupLatLng: pickupLatLng,
      pickupAddress: pickupAddress,
      dropLatLng: dropLatLng,
      dropAddress: dropAddress,
      distanceKm: distanceKm ?? this.distanceKm,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      estimatedFare: estimatedFare ?? this.estimatedFare,
      otp: otp,
      paymentMode: paymentMode,
      createdAt: createdAt,
      waitingSeconds: waitingSeconds ?? this.waitingSeconds,
    );
  }
}
