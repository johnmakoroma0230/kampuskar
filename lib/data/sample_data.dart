import '../models/models.dart';

/// Demo data for the Limkokwing pilot. Distances are sample planning
/// estimates and should be replaced with GPS/route estimates in production.
class SampleData {
  SampleData._();

  static const campuses = <Campus>[
    Campus(name: 'Limkokwing University', city: 'Freetown', active: true),
    Campus(name: 'Fourah Bay College', city: 'Freetown'),
    Campus(name: 'IPAM', city: 'Freetown'),
    Campus(name: 'COMAHS', city: 'Freetown'),
    Campus(name: 'Milton Margai Technical University', city: 'Freetown'),
  ];

  static List<Campus> get activeCampuses =>
      campuses.where((c) => c.active).toList();

  static const pickupPoints = <String>[
    'Main Gate pickup point',
    'Library standby point',
    'Car park standby point',
    'Faculty block pickup point',
  ];

  /// Destination → sample distance from campus (km).
  static const destinations = <String, double>{
    'Jui': 6,
    'Lumley': 14,
    'Wellington': 9,
    'Kissy': 11,
    'Waterloo': 10,
    'Hastings': 4,
    'Central Freetown': 16,
    'Aberdeen': 18,
  };

  static const complaintCategories = <String>[
    'Fare dispute',
    'Driver behaviour',
    'Safety concern',
    'Lost item',
    'Vehicle condition',
    'App problem',
    'Other',
  ];

  static const paymentMethods = <String>[
    'Cash to driver',
    'Orange Money',
    'Afrimoney',
  ];

  /// Mobile money is planned for Phase 3, so only cash is enabled now.
  static const enabledPaymentMethods = <String>{'Cash to driver'};

  static final drivers = <Driver>[
    Driver(
      id: 'DRV-001',
      fullName: 'Ibrahim Kamara',
      phone: '077000111',
      vehicleType: VehicleType.taxi,
      plateNumber: 'AKD 214',
      vehicleColour: 'Yellow',
      licenceNumber: 'SL-DL-48213',
      licenceExpiry: DateTime(2028, 6, 30),
      supplyModel: SupplyModel.independent,
      status: DriverStatus.approved,
      rating: 4.8,
      completedTrips: 132,
      isOnline: true,
    ),
    Driver(
      id: 'DRV-002',
      fullName: 'Fatmata Sesay',
      phone: '076555222',
      vehicleType: VehicleType.kekeh,
      plateNumber: 'KKH 5531',
      vehicleColour: 'Blue',
      licenceNumber: 'SL-DL-77120',
      licenceExpiry: DateTime(2027, 11, 15),
      supplyModel: SupplyModel.ownerPartnership,
      status: DriverStatus.approved,
      rating: 4.6,
      completedTrips: 87,
      isOnline: true,
    ),
    Driver(
      id: 'DRV-003',
      fullName: 'Alusine Conteh',
      phone: '078333444',
      vehicleType: VehicleType.privateCar,
      plateNumber: 'AJB 902',
      vehicleColour: 'Silver',
      licenceNumber: 'SL-DL-30558',
      licenceExpiry: DateTime(2029, 1, 10),
      supplyModel: SupplyModel.companyFleet,
      status: DriverStatus.approved,
      rating: 4.9,
      completedTrips: 54,
      isOnline: true,
    ),
    Driver(
      id: 'DRV-004',
      fullName: 'Mohamed Bangura',
      phone: '079888777',
      vehicleType: VehicleType.kekeh,
      plateNumber: 'KKE 1207',
      vehicleColour: 'Green',
      licenceNumber: 'SL-DL-91834',
      licenceExpiry: DateTime(2027, 4, 2),
      supplyModel: SupplyModel.independent,
    ),
  ];

  static const departures = <Departure>[
    Departure(id: 'DEP-01', destination: 'Jui', slot: DepartureSlot.morning, vehicleType: VehicleType.taxi, distanceKm: 6, seatsTaken: 2),
    Departure(id: 'DEP-02', destination: 'Lumley', slot: DepartureSlot.morning, vehicleType: VehicleType.taxi, distanceKm: 14, seatsTaken: 3),
    Departure(id: 'DEP-03', destination: 'Wellington', slot: DepartureSlot.afternoon, vehicleType: VehicleType.kekeh, distanceKm: 9, seatsTaken: 1),
    Departure(id: 'DEP-04', destination: 'Jui', slot: DepartureSlot.afternoon, vehicleType: VehicleType.kekeh, distanceKm: 6, seatsTaken: 3),
    Departure(id: 'DEP-05', destination: 'Lumley', slot: DepartureSlot.evening, vehicleType: VehicleType.taxi, distanceKm: 14, seatsTaken: 1),
    Departure(id: 'DEP-06', destination: 'Kissy', slot: DepartureSlot.evening, vehicleType: VehicleType.taxi, distanceKm: 11),
    Departure(id: 'DEP-07', destination: 'Jui', slot: DepartureSlot.night, vehicleType: VehicleType.taxi, distanceKm: 6, seatsTaken: 2),
    Departure(id: 'DEP-08', destination: 'Central Freetown', slot: DepartureSlot.night, vehicleType: VehicleType.privateCar, distanceKm: 16, seatsTaken: 1),
  ];
}
