import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import '../core/constants/fare_constants.dart';
import '../models/ride_model.dart';
import 'location_service.dart';
import 'routing_service.dart';

class RideController extends ChangeNotifier {
  bool isOnline = false;
  LatLng driverLocation = LocationService.defaultBengaluru;
  String currentAreaLabel = 'Locating GPS...';

  RideStatus status = RideStatus.idle;
  RideModel? activeRide;
  List<LatLng> routePolyline = [];
  double activeRouteDistanceKm = 0;
  int activeRouteEtaMin = 0;

  final List<RideModel> completedRides = [];
  double todayEarnings = 0;

  StreamSubscription<LatLng>? _gpsSub;
  Timer? _waitingTimer;

  Future<void> initLocation() async {
    driverLocation = await LocationService.getCurrentLatLng();
    notifyListeners();
    currentAreaLabel = await RoutingService.getAddressFromLatLng(driverLocation);
    notifyListeners();
  }

  Future<void> toggleOnline(bool online) async {
    isOnline = online;
    if (isOnline) {
      final ok = await LocationService.ensurePermission();
      if (ok) {
        _gpsSub?.cancel();
        _gpsSub = LocationService.getLocationStream().listen((loc) {
          driverLocation = loc;
          // TODO: Push lat/lng to Firebase Realtime DB 'active_drivers/{uid}' here
          notifyListeners();
        });
      }
    } else {
      await _gpsSub?.cancel();
      _gpsSub = null;
      if (status == RideStatus.incoming) {
        declineRide();
      }
    }
    notifyListeners();
  }

  /// Generates a realistic Bengaluru ride request near the driver's live GPS for instant testing.
  Future<void> simulateIncomingRide() async {
    if (!isOnline || status != RideStatus.idle) return;

    final pickup = LatLng(
      driverLocation.latitude + 0.0085,
      driverLocation.longitude + 0.0062,
    );
    final drop = LatLng(
      driverLocation.latitude + 0.0320,
      driverLocation.longitude + 0.0245,
    );

    final tripRoute = await RoutingService.getRoute(pickup, drop);
    final fare = FareConstants.calculateFare(distanceKm: tripRoute.distanceKm);

    activeRide = RideModel(
      id: 'NA-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      customerName: 'Karthik Rao',
      customerPhone: '+919876543210',
      customerRating: 4.8,
      pickupLatLng: pickup,
      pickupAddress: 'JP Nagar Metro Station Gate 2',
      dropLatLng: drop,
      dropAddress: 'Jayanagar 4th Block Complex',
      distanceKm: tripRoute.distanceKm,
      etaMinutes: tripRoute.durationMinutes,
      estimatedFare: fare,
      otp: '4821',
      paymentMode: 'UPI',
      createdAt: DateTime.now(),
    );

    status = RideStatus.incoming;
    notifyListeners();
  }

  Future<void> acceptRide() async {
    if (activeRide == null) return;
    status = RideStatus.headingToPickup;
    notifyListeners();

    final toPickup = await RoutingService.getRoute(
      driverLocation,
      activeRide!.pickupLatLng,
    );
    routePolyline = toPickup.points;
    activeRouteDistanceKm = toPickup.distanceKm;
    activeRouteEtaMin = toPickup.durationMinutes;
    notifyListeners();
  }

  void declineRide() {
    activeRide = null;
    routePolyline = [];
    status = RideStatus.idle;
    notifyListeners();
  }

  void markArrivedAtPickup() {
    if (activeRide == null) return;
    status = RideStatus.arrivedAtPickup;
    _waitingTimer?.cancel();
    _waitingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (activeRide != null) {
        activeRide = activeRide!.copyWith(
          waitingSeconds: activeRide!.waitingSeconds + 1,
        );
        notifyListeners();
      }
    });
    notifyListeners();
  }

  Future<bool> verifyOtpAndStartTrip(String enteredOtp) async {
    if (activeRide == null) return false;
    if (enteredOtp.trim() != activeRide!.otp) return false;

    _waitingTimer?.cancel();
    status = RideStatus.ongoing;
    notifyListeners();

    final toDrop = await RoutingService.getRoute(
      activeRide!.pickupLatLng,
      activeRide!.dropLatLng,
    );
    routePolyline = toDrop.points;
    activeRouteDistanceKm = toDrop.distanceKm;
    activeRouteEtaMin = toDrop.durationMinutes;
    notifyListeners();
    return true;
  }

  void completeRide() {
    if (activeRide == null) return;
    _waitingTimer?.cancel();

    final waitMins = (activeRide!.waitingSeconds / 60).floor();
    final finalFare = FareConstants.calculateFare(
      distanceKm: activeRide!.distanceKm,
      waitingMinutes: waitMins,
    );

    activeRide = activeRide!.copyWith(estimatedFare: finalFare);
    status = RideStatus.completed;
    notifyListeners();
  }

  void confirmPaymentCollected() {
    if (activeRide == null) return;
    completedRides.insert(0, activeRide!);
    todayEarnings += activeRide!.estimatedFare;
    activeRide = null;
    routePolyline = [];
    status = RideStatus.idle;
    notifyListeners();
  }

  @override
  void dispose() {
    _gpsSub?.cancel();
    _waitingTimer?.cancel();
    super.dispose();
  }
}
