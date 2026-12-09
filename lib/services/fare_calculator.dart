import '../models/enums.dart';

/// Result of a fare estimate. All amounts are in Sierra Leone Leones (SLE).
class FareQuote {
  const FareQuote({
    required this.vehicleType,
    required this.mode,
    required this.distanceKm,
    required this.baseFare,
    required this.distanceCharge,
    required this.total,
    required this.passengers,
  });

  final VehicleType vehicleType;
  final RideMode mode;
  final double distanceKm;
  final double baseFare;
  final double distanceCharge;
  final double total;
  final int passengers;

  /// Amount each passenger pays (equal split for shared rides).
  double get perPassenger =>
      FareCalculator.round2(passengers <= 1 ? total : total / passengers);

  /// 5% platform commission on independent-driver rides.
  double get commission => FareCalculator.round2(total * FareCalculator.commissionRate);

  /// Driver keeps 95% of the fare.
  double get driverShare => FareCalculator.round2(total - commission);
}

/// Implements the planning fare model from the KampusKar proposal:
/// fare = base fare + (rate per km × distance), subject to a minimum fare.
class FareCalculator {
  FareCalculator._();

  static const double commissionRate = 0.05;

  static double round2(double value) => (value * 100).roundToDouble() / 100;

  /// Minimum fare is the price of a 1 km journey.
  static double minimumFare(VehicleType type) => type.baseFare + type.perKm;

  static FareQuote quote({
    required VehicleType vehicleType,
    required double distanceKm,
    RideMode mode = RideMode.private,
    int passengers = 1,
  }) {
    final km = distanceKm < 0 ? 0.0 : distanceKm;
    final distanceCharge = vehicleType.perKm * km;
    var total = vehicleType.baseFare + distanceCharge;
    final minimum = minimumFare(vehicleType);
    if (total < minimum) total = minimum;

    final riders = mode == RideMode.shared
        ? passengers.clamp(2, vehicleType.seats).toInt()
        : 1;

    return FareQuote(
      vehicleType: vehicleType,
      mode: mode,
      distanceKm: km,
      baseFare: vehicleType.baseFare,
      distanceCharge: round2(distanceCharge),
      total: round2(total),
      passengers: riders,
    );
  }
}
