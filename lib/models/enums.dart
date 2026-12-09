import 'package:flutter/material.dart';

/// Vehicle categories offered on KampusKar with the planning fare rates
/// from the proposal (base fare + rate per kilometre, in SLE).
enum VehicleType {
  kekeh('Kekeh', Icons.electric_rickshaw, 15, 6, 3),
  taxi('Taxi', Icons.local_taxi, 25, 10, 4),
  privateCar('Private car', Icons.directions_car, 40, 14, 4);

  const VehicleType(this.label, this.icon, this.baseFare, this.perKm, this.seats);

  final String label;
  final IconData icon;
  final double baseFare;
  final double perKm;

  /// Maximum safe passenger seats used for shared-ride grouping.
  final int seats;
}

enum RideMode {
  private('Private ride', 'Just you, direct to your destination'),
  shared('Shared ride', 'Split the fare with others going your way');

  const RideMode(this.label, this.description);
  final String label;
  final String description;
}

/// Trip life cycle described in the proposal:
/// requested → accepted → in progress → completed (or cancelled).
enum TripStatus {
  requested('Requested'),
  accepted('Driver on the way'),
  inProgress('In progress'),
  completed('Completed'),
  cancelled('Cancelled');

  const TripStatus(this.label);
  final String label;

  bool get isActive =>
      this == TripStatus.requested ||
      this == TripStatus.accepted ||
      this == TripStatus.inProgress;
}

enum UserRole {
  passenger('Passenger'),
  driver('Driver'),
  admin('Administrator');

  const UserRole(this.label);
  final String label;
}

enum DriverStatus {
  pending('Pending approval'),
  approved('Approved'),
  suspended('Suspended');

  const DriverStatus(this.label);
  final String label;
}

/// The three vehicle-supply models in the proposal.
enum SupplyModel {
  independent(
    'Independent driver',
    'You own or lawfully operate the vehicle. You keep 95% of each fare; KampusKar takes a 5% commission.',
  ),
  ownerPartnership(
    'Vehicle-owner partnership',
    'Vehicle owner receives 25% of fare revenue; KampusKar keeps 75% to pay the driver, fuel and maintenance.',
  ),
  companyFleet(
    'KampusKar fleet (employed driver)',
    'You drive a KampusKar-owned vehicle and are paid by the company. KampusKar receives the full fare.',
  );

  const SupplyModel(this.label, this.description);
  final String label;
  final String description;
}

/// Scheduled "board and go" departure periods after classes.
enum DepartureSlot {
  morning('After morning classes', '12:30'),
  afternoon('After afternoon classes', '15:30'),
  evening('After evening classes', '18:30'),
  night('After night classes', '21:00');

  const DepartureSlot(this.label, this.time);
  final String label;
  final String time;
}
