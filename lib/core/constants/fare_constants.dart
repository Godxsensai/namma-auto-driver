class FareConstants {
  // Bengaluru Auto-Rickshaw Base Tariff (customizable)
  static const double baseFare = 30.0; // First 2 km
  static const double baseDistanceKm = 2.0;
  static const double perKmRate = 15.0; // After 2 km
  static const double waitingPerMinute = 1.0; // After 5 free mins
  static const int freeWaitingMinutes = 5;
  static const double nightMultiplier = 1.5; // 10 PM to 5 AM

  static bool isNightTime([DateTime? now]) {
    final hour = (now ?? DateTime.now()).hour;
    return hour >= 22 || hour < 5;
  }

  static double calculateFare({
    required double distanceKm,
    int waitingMinutes = 0,
    DateTime? time,
  }) {
    double fare = baseFare;
    if (distanceKm > baseDistanceKm) {
      fare += (distanceKm - baseDistanceKm) * perKmRate;
    }
    if (waitingMinutes > freeWaitingMinutes) {
      fare += (waitingMinutes - freeWaitingMinutes) * waitingPerMinute;
    }
    if (isNightTime(time)) {
      fare *= nightMultiplier;
    }
    return fare.roundToDouble();
  }
}
