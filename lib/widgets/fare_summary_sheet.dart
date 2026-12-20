import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/ride_model.dart';

class FareSummarySheet extends StatelessWidget {
  final RideModel ride;
  final VoidCallback onCollected;

  const FareSummarySheet({
    super.key,
    required this.ride,
    required this.onCollected,
  });

  @override
  Widget build(BuildContext context) {
    final waitMins = (ride.waitingSeconds / 60).floor();

    return Container(
      margin: const EdgeInsets.all(14),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.neonGreen, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'TRIP COMPLETED',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.neonGreen,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '₹${ride.estimatedFare.toStringAsFixed(0)}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 44,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            'Collect via ${ride.paymentMode} • 0% Commission',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.neonBlue, fontSize: 13),
          ),
          const Divider(color: Colors.white12, height: 24),
          _RowItem('Distance', '${ride.distanceKm} km'),
          _RowItem('Waiting Time', '$waitMins min'),
          _RowItem('Customer', ride.customerName),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: onCollected,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.neonGreen,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text(
              'PAYMENT COLLECTED',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  final String left;
  final String right;
  const _RowItem(this.left, this.right);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(left, style: const TextStyle(color: AppTheme.textSecondary)),
          Text(right,
              style: const TextStyle(
                  color: AppTheme.textPrimary, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
