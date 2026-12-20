import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/app_theme.dart';
import '../models/ride_model.dart';
import '../services/ride_controller.dart';
import '../widgets/fare_summary_sheet.dart';
import '../widgets/otp_dialog.dart';
import '../widgets/ride_request_modal.dart';

class HomeScreen extends StatefulWidget {
  final RideController controller;

  const HomeScreen({super.key, required this.controller});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MapController _mapController = MapController();

  Future<void> _launchGoogleMapsNav(LatLng target) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${target.latitude},${target.longitude}&travelmode=driving',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _callCustomer(String phone) async {
    final uri = Uri.parse('tel:$phone');
    await launchUrl(uri);
  }

  void _recenterMap() {
    _mapController.move(widget.controller.driverLocation, 15.5);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final ride = ctrl.activeRide;

        final markers = <Marker>[
          Marker(
            point: ctrl.driverLocation,
            width: 46,
            height: 46,
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.neonYellow,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.neonYellow.withAlpha(120),
                    blurRadius: 14,
                  ),
                ],
              ),
              child: const Icon(Icons.electric_rickshaw, color: Colors.black, size: 24),
            ),
          ),
        ];

        if (ride != null && ctrl.status != RideStatus.idle) {
          markers.add(
            Marker(
              point: ride.pickupLatLng,
              width: 42,
              height: 42,
              child: const Icon(Icons.location_on, color: AppTheme.neonGreen, size: 40),
            ),
          );
          if (ctrl.status == RideStatus.ongoing) {
            markers.add(
              Marker(
                point: ride.dropLatLng,
                width: 42,
                height: 42,
                child: const Icon(Icons.flag_circle, color: AppTheme.dangerRed, size: 38),
              ),
            );
          }
        }

        return Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: ctrl.driverLocation,
                initialZoom: 15.0,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
                  subdomains: const ['a', 'b', 'c', 'd'],
                  userAgentPackageName: 'com.nammaauto.driver',
                ),
                if (ctrl.routePolyline.isNotEmpty)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: ctrl.routePolyline,
                        strokeWidth: 5.5,
                        color: ctrl.status == RideStatus.ongoing
                            ? AppTheme.neonBlue
                            : AppTheme.neonYellow,
                      ),
                    ],
                  ),
                MarkerLayer(markers: markers),
              ],
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceDark.withAlpha(235),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.currency_rupee,
                              color: AppTheme.neonGreen, size: 18),
                          Text(
                            ctrl.todayEarnings.toStringAsFixed(0),
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),

                    GestureDetector(
                      onTap: () => ctrl.toggleOnline(!ctrl.isOnline),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        decoration: BoxDecoration(
                          color: ctrl.isOnline ? AppTheme.neonGreen : AppTheme.cardDark,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: ctrl.isOnline ? AppTheme.neonGreen : Colors.white24,
                            width: 1.5,
                          ),
                          boxShadow: ctrl.isOnline
                              ? [
                                  BoxShadow(
                                    color: AppTheme.neonGreen.withAlpha(100),
                                    blurRadius: 16,
                                  )
                                ]
                              : [],
                        ),
                        child: Row(
                          children: [
                            Icon(
                              ctrl.isOnline ? Icons.power_settings_new : Icons.bedtime,
                              color: ctrl.isOnline ? Colors.black : AppTheme.textSecondary,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              ctrl.isOnline ? 'ONLINE' : 'GO ONLINE',
                              style: TextStyle(
                                color: ctrl.isOnline ? Colors.black : AppTheme.textPrimary,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Positioned(
              right: 14,
              bottom: ctrl.status == RideStatus.idle ? 120 : 280,
              child: Column(
                children: [
                  FloatingActionButton.small(
                    heroTag: 'recenter',
                    backgroundColor: AppTheme.surfaceDark,
                    foregroundColor: AppTheme.neonBlue,
                    onPressed: _recenterMap,
                    child: const Icon(Icons.my_location),
                  ),
                  if (ctrl.isOnline && ctrl.status == RideStatus.idle) ...[
                    const SizedBox(height: 10),
                    FloatingActionButton.extended(
                      heroTag: 'demo_ride',
                      backgroundColor: AppTheme.neonYellow,
                      foregroundColor: Colors.black,
                      onPressed: ctrl.simulateIncomingRide,
                      icon: const Icon(Icons.bolt),
                      label: const Text('TEST RIDE',
                          style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ],
                ],
              ),
            ),

            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _buildBottomPanel(context, ctrl),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBottomPanel(BuildContext context, RideController ctrl) {
    final ride = ctrl.activeRide;

    if (ctrl.status == RideStatus.incoming && ride != null) {
      return RideRequestModal(
        ride: ride,
        onAccept: ctrl.acceptRide,
        onDecline: ctrl.declineRide,
      );
    }

    if (ctrl.status == RideStatus.completed && ride != null) {
      return FareSummarySheet(
        ride: ride,
        onCollected: ctrl.confirmPaymentCollected,
      );
    }

    if (ride != null &&
        (ctrl.status == RideStatus.headingToPickup ||
            ctrl.status == RideStatus.arrivedAtPickup ||
            ctrl.status == RideStatus.ongoing)) {
      final isPickupPhase = ctrl.status != RideStatus.ongoing;
      final navTarget = isPickupPhase ? ride.pickupLatLng : ride.dropLatLng;
      final waitMin = (ride.waitingSeconds ~/ 60).toString().padLeft(2, '0');
      final waitSec = (ride.waitingSeconds % 60).toString().padLeft(2, '0');

      return Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ctrl.status == RideStatus.headingToPickup
                          ? 'HEADING TO PICKUP'
                          : ctrl.status == RideStatus.arrivedAtPickup
                              ? 'WAITING FOR CUSTOMER ($waitMin:$waitSec)'
                              : 'ONGOING TRIP',
                      style: TextStyle(
                        color: ctrl.status == RideStatus.ongoing
                            ? AppTheme.neonBlue
                            : AppTheme.neonYellow,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ride.customerName,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => _callCustomer(ride.customerPhone),
                      style: IconButton.styleFrom(backgroundColor: AppTheme.cardDark),
                      icon: const Icon(Icons.call, color: AppTheme.neonGreen),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => _launchGoogleMapsNav(navTarget),
                      style: IconButton.styleFrom(backgroundColor: AppTheme.neonBlue),
                      icon: const Icon(Icons.navigation, color: Colors.black),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              isPickupPhase ? ride.pickupAddress : ride.dropAddress,
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 14),
            if (ctrl.status == RideStatus.headingToPickup)
              ElevatedButton(
                onPressed: ctrl.markArrivedAtPickup,
                child: const Text('ARRIVED AT PICKUP'),
              )
            else if (ctrl.status == RideStatus.arrivedAtPickup)
              ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => OtpDialog(
                      demoHintOtp: ride.otp,
                      onVerify: ctrl.verifyOtpAndStartTrip,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.neonGreen,
                  foregroundColor: Colors.black,
                ),
                child: const Text('ENTER OTP & START TRIP'),
              )
            else
              ElevatedButton(
                onPressed: ctrl.completeRide,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.dangerRed,
                  foregroundColor: Colors.white,
                ),
                child: const Text('COMPLETE RIDE'),
              ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark.withAlpha(242),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Icon(
            ctrl.isOnline ? Icons.radar : Icons.pause_circle_outline,
            color: ctrl.isOnline ? AppTheme.neonGreen : AppTheme.textSecondary,
            size: 28,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  ctrl.isOnline
                      ? 'Searching for nearby rides...'
                      : 'You are currently Offline',
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  ctrl.currentAreaLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
