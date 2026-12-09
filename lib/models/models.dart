import '../services/fare_calculator.dart';
import 'enums.dart';

export 'enums.dart';

class Campus {
  const Campus({required this.name, required this.city, this.active = false});

  final String name;
  final String city;

  /// Only the Limkokwing pilot campus is active in Phase 2.
  final bool active;
}

class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.role,
    required this.campus,
    required this.universityId,
    this.email,
    this.emergencyContactName,
    this.emergencyContactPhone,
  });

  final String id;
  final String fullName;
  final String phone;
  final UserRole role;
  final String campus;
  final String universityId;
  final String? email;
  final String? emergencyContactName;
  final String? emergencyContactPhone;

  String get firstName => fullName.trim().split(' ').first;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }

  AppUser copyWith({
    String? fullName,
    String? email,
    String? campus,
    UserRole? role,
    String? emergencyContactName,
    String? emergencyContactPhone,
  }) {
    return AppUser(
      id: id,
      fullName: fullName ?? this.fullName,
      phone: phone,
      role: role ?? this.role,
      campus: campus ?? this.campus,
      universityId: universityId,
      email: email ?? this.email,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone: emergencyContactPhone ?? this.emergencyContactPhone,
    );
  }
}

class Driver {
  const Driver({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.vehicleType,
    required this.plateNumber,
    required this.vehicleColour,
    required this.licenceNumber,
    required this.licenceExpiry,
    required this.supplyModel,
    this.status = DriverStatus.pending,
    this.rating = 0,
    this.completedTrips = 0,
    this.isOnline = false,
  });

  final String id;
  final String fullName;
  final String phone;
  final VehicleType vehicleType;
  final String plateNumber;
  final String vehicleColour;
  final String licenceNumber;
  final DateTime licenceExpiry;
  final SupplyModel supplyModel;
  final DriverStatus status;
  final double rating;
  final int completedTrips;
  final bool isOnline;

  Driver copyWith({
    DriverStatus? status,
    double? rating,
    int? completedTrips,
    bool? isOnline,
  }) {
    return Driver(
      id: id,
      fullName: fullName,
      phone: phone,
      vehicleType: vehicleType,
      plateNumber: plateNumber,
      vehicleColour: vehicleColour,
      licenceNumber: licenceNumber,
      licenceExpiry: licenceExpiry,
      supplyModel: supplyModel,
      status: status ?? this.status,
      rating: rating ?? this.rating,
      completedTrips: completedTrips ?? this.completedTrips,
      isOnline: isOnline ?? this.isOnline,
    );
  }
}

class Trip {
  const Trip({
    required this.id,
    required this.passengerId,
    required this.pickup,
    required this.destination,
    required this.quote,
    required this.status,
    required this.createdAt,
    required this.paymentMethod,
    this.driver,
    this.rating,
    this.feedback,
    this.note,
  });

  final String id;
  final String passengerId;
  final String pickup;
  final String destination;
  final FareQuote quote;
  final TripStatus status;
  final DateTime createdAt;
  final String paymentMethod;
  final Driver? driver;
  final int? rating;
  final String? feedback;
  final String? note;

  VehicleType get vehicleType => quote.vehicleType;
  RideMode get mode => quote.mode;

  Trip copyWith({
    TripStatus? status,
    Driver? driver,
    int? rating,
    String? feedback,
  }) {
    return Trip(
      id: id,
      passengerId: passengerId,
      pickup: pickup,
      destination: destination,
      quote: quote,
      status: status ?? this.status,
      createdAt: createdAt,
      paymentMethod: paymentMethod,
      driver: driver ?? this.driver,
      rating: rating ?? this.rating,
      feedback: feedback ?? this.feedback,
      note: note,
    );
  }
}

class Departure {
  const Departure({
    required this.id,
    required this.destination,
    required this.slot,
    required this.vehicleType,
    required this.distanceKm,
    this.seatsTaken = 0,
    this.reservedByMe = false,
  });

  final String id;
  final String destination;
  final DepartureSlot slot;
  final VehicleType vehicleType;
  final double distanceKm;
  final int seatsTaken;
  final bool reservedByMe;

  int get seatsTotal => vehicleType.seats;
  int get seatsLeft => seatsTotal - seatsTaken;
  bool get isFull => seatsLeft <= 0;

  /// Each passenger pays an equal share of a full vehicle's fare.
  double get farePerSeat => FareCalculator.quote(
        vehicleType: vehicleType,
        distanceKm: distanceKm,
        mode: RideMode.shared,
        passengers: vehicleType.seats,
      ).perPassenger;

  Departure copyWith({int? seatsTaken, bool? reservedByMe}) {
    return Departure(
      id: id,
      destination: destination,
      slot: slot,
      vehicleType: vehicleType,
      distanceKm: distanceKm,
      seatsTaken: seatsTaken ?? this.seatsTaken,
      reservedByMe: reservedByMe ?? this.reservedByMe,
    );
  }
}

class Complaint {
  const Complaint({
    required this.id,
    required this.category,
    required this.description,
    required this.createdAt,
    required this.reporterName,
    this.tripId,
    this.urgent = false,
    this.resolved = false,
  });

  final String id;
  final String category;
  final String description;
  final DateTime createdAt;
  final String reporterName;
  final String? tripId;
  final bool urgent;
  final bool resolved;

  Complaint copyWith({bool? resolved}) {
    return Complaint(
      id: id,
      category: category,
      description: description,
      createdAt: createdAt,
      reporterName: reporterName,
      tripId: tripId,
      urgent: urgent,
      resolved: resolved ?? this.resolved,
    );
  }
}

/// Data passed from the Book Ride screen to the Confirm Ride screen.
class BookingRequest {
  const BookingRequest({
    required this.pickup,
    required this.destination,
    required this.quote,
    this.note,
  });

  final String pickup;
  final String destination;
  final FareQuote quote;
  final String? note;
}

/// Optional data used to pre-fill the Book Ride screen ("Book again").
class BookingPrefill {
  const BookingPrefill({this.destination, this.vehicleType});
  final String? destination;
  final VehicleType? vehicleType;
}
