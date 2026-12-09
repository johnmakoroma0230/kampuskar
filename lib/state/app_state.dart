import 'package:flutter/foundation.dart';

import '../data/sample_data.dart';
import '../models/models.dart';
import '../services/fare_calculator.dart';
import '../utils/validators.dart';

/// Central in-memory state for the prototype. In production this would be
/// backed by Supabase (authentication, database and real-time updates).
class AppState extends ChangeNotifier {
  AppState() {
    _seed();
  }

  final List<AppUser> _users = [];
  final Map<String, String> _passwords = {};
  final List<Driver> _drivers = [];
  final List<Trip> _trips = [];
  final List<Departure> _departures = [];
  final List<Complaint> _complaints = [];

  AppUser? _currentUser;
  String? _currentDriverId;
  int _counter = 1000;

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  List<Driver> get drivers => List.unmodifiable(_drivers);
  List<Departure> get departures => List.unmodifiable(_departures);
  List<Complaint> get complaints => List.unmodifiable(_complaints.reversed);

  List<Driver> get pendingDrivers =>
      _drivers.where((d) => d.status == DriverStatus.pending).toList();

  List<Trip> get myTrips {
    final user = _currentUser;
    if (user == null) return [];
    final list = _trips.where((t) => t.passengerId == user.id).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Trip? get activeTrip {
    for (final t in myTrips) {
      if (t.status.isActive) return t;
    }
    return null;
  }

  Driver? get currentDriver {
    if (_currentDriverId == null) return null;
    return _drivers.firstWhere((d) => d.id == _currentDriverId);
  }

  List<Trip> get allTrips => List.unmodifiable(_trips);

  double get totalCommission => _trips
      .where((t) => t.status == TripStatus.completed)
      .fold(0.0, (sum, t) => sum + t.quote.commission);

  Trip tripById(String id) => _trips.firstWhere((t) => t.id == id);

  String _nextId(String prefix) => '$prefix-${_counter++}';

  // ---------------------------------------------------------------------------
  // Authentication
  // ---------------------------------------------------------------------------

  /// Returns `null` on success, or an error message.
  String? login(String phone, String password) {
    final p = Validators.normalisePhone(phone);
    final matches = _users.where((u) => u.phone == p);
    if (matches.isEmpty) return 'No account found for this number';
    if (_passwords[p] != password) return 'Incorrect password';
    _currentUser = matches.first;
    final driverMatch = _drivers.where((d) => d.phone == p);
    _currentDriverId = driverMatch.isEmpty ? null : driverMatch.first.id;
    notifyListeners();
    return null;
  }

  String? register({
    required String fullName,
    required String phone,
    required String password,
    required String campus,
    required String universityId,
    required UserRole role,
    String? email,
  }) {
    final p = Validators.normalisePhone(phone);
    if (_users.any((u) => u.phone == p)) {
      return 'An account with this number already exists';
    }
    final user = AppUser(
      id: _nextId('USR'),
      fullName: fullName.trim(),
      phone: p,
      role: role,
      campus: campus,
      universityId: universityId.trim(),
      email: (email == null || email.trim().isEmpty) ? null : email.trim(),
    );
    _users.add(user);
    _passwords[p] = password;
    _currentUser = user;
    _currentDriverId = null;
    notifyListeners();
    return null;
  }

  bool phoneExists(String phone) =>
      _users.any((u) => u.phone == Validators.normalisePhone(phone));

  void resetPassword(String phone, String newPassword) {
    _passwords[Validators.normalisePhone(phone)] = newPassword;
  }

  void updateProfile(AppUser updated) {
    final i = _users.indexWhere((u) => u.id == updated.id);
    if (i != -1) _users[i] = updated;
    _currentUser = updated;
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    _currentDriverId = null;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Rides
  // ---------------------------------------------------------------------------

  Trip requestTrip(BookingRequest request, String paymentMethod) {
    final trip = Trip(
      id: _nextId('KK'),
      passengerId: _currentUser!.id,
      pickup: request.pickup,
      destination: request.destination,
      quote: request.quote,
      status: TripStatus.requested,
      createdAt: DateTime.now(),
      paymentMethod: paymentMethod,
      note: request.note,
    );
    _trips.add(trip);
    notifyListeners();
    return trip;
  }

  /// Simulates the matching system moving a trip to its next stage.
  void advanceTrip(String tripId) {
    final i = _trips.indexWhere((t) => t.id == tripId);
    if (i == -1) return;
    final trip = _trips[i];
    switch (trip.status) {
      case TripStatus.requested:
        _trips[i] = trip.copyWith(
          status: TripStatus.accepted,
          driver: _matchDriver(trip.vehicleType),
        );
      case TripStatus.accepted:
        _trips[i] = trip.copyWith(status: TripStatus.inProgress);
      case TripStatus.inProgress:
        _trips[i] = trip.copyWith(status: TripStatus.completed);
      case TripStatus.completed:
      case TripStatus.cancelled:
        return;
    }
    notifyListeners();
  }

  Driver _matchDriver(VehicleType type) {
    final available = _drivers.where((d) =>
        d.status == DriverStatus.approved && d.isOnline && d.vehicleType == type);
    if (available.isNotEmpty) return available.first;
    return _drivers.firstWhere((d) => d.status == DriverStatus.approved);
  }

  void cancelTrip(String tripId) {
    final i = _trips.indexWhere((t) => t.id == tripId);
    if (i == -1) return;
    _trips[i] = _trips[i].copyWith(status: TripStatus.cancelled);
    notifyListeners();
  }

  void rateTrip(String tripId, int rating, String? feedback) {
    final i = _trips.indexWhere((t) => t.id == tripId);
    if (i == -1) return;
    _trips[i] = _trips[i].copyWith(rating: rating, feedback: feedback);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Shared departures
  // ---------------------------------------------------------------------------

  /// Returns `null` on success or a reason the seat could not be reserved.
  String? reserveSeat(String departureId) {
    final i = _departures.indexWhere((d) => d.id == departureId);
    if (i == -1) return 'Departure not found';
    final dep = _departures[i];
    if (dep.reservedByMe) return 'You already have a seat on this departure';
    if (dep.isFull) return 'This departure is full';
    _departures[i] = dep.copyWith(seatsTaken: dep.seatsTaken + 1, reservedByMe: true);
    notifyListeners();
    return null;
  }

  void cancelSeat(String departureId) {
    final i = _departures.indexWhere((d) => d.id == departureId);
    if (i == -1 || !_departures[i].reservedByMe) return;
    final dep = _departures[i];
    _departures[i] = dep.copyWith(seatsTaken: dep.seatsTaken - 1, reservedByMe: false);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Complaints
  // ---------------------------------------------------------------------------

  Complaint submitComplaint({
    required String category,
    required String description,
    String? tripId,
    bool urgent = false,
  }) {
    final c = Complaint(
      id: _nextId('CMP'),
      category: category,
      description: description.trim(),
      createdAt: DateTime.now(),
      reporterName: _currentUser?.fullName ?? 'Guest',
      tripId: tripId,
      urgent: urgent,
    );
    _complaints.add(c);
    notifyListeners();
    return c;
  }

  void resolveComplaint(String id) {
    final i = _complaints.indexWhere((c) => c.id == id);
    if (i == -1) return;
    _complaints[i] = _complaints[i].copyWith(resolved: true);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Drivers
  // ---------------------------------------------------------------------------

  Driver registerDriver({
    required String licenceNumber,
    required DateTime licenceExpiry,
    required VehicleType vehicleType,
    required String plateNumber,
    required String vehicleColour,
    required SupplyModel supplyModel,
  }) {
    final user = _currentUser!;
    final driver = Driver(
      id: _nextId('DRV'),
      fullName: user.fullName,
      phone: user.phone,
      vehicleType: vehicleType,
      plateNumber: plateNumber.trim().toUpperCase(),
      vehicleColour: vehicleColour.trim(),
      licenceNumber: licenceNumber.trim().toUpperCase(),
      licenceExpiry: licenceExpiry,
      supplyModel: supplyModel,
    );
    _drivers.add(driver);
    _currentDriverId = driver.id;
    _currentUser = user.copyWith(role: UserRole.driver);
    final i = _users.indexWhere((u) => u.id == user.id);
    if (i != -1) _users[i] = _currentUser!;
    notifyListeners();
    return driver;
  }

  void setDriverStatus(String driverId, DriverStatus status) {
    final i = _drivers.indexWhere((d) => d.id == driverId);
    if (i == -1) return;
    _drivers[i] = _drivers[i].copyWith(
      status: status,
      isOnline: status == DriverStatus.approved ? _drivers[i].isOnline : false,
    );
    notifyListeners();
  }

  void toggleOnline(bool online) {
    final d = currentDriver;
    if (d == null || d.status != DriverStatus.approved) return;
    final i = _drivers.indexWhere((x) => x.id == d.id);
    _drivers[i] = d.copyWith(isOnline: online);
    notifyListeners();
  }

  /// Completed trips handled by the signed-in driver.
  List<Trip> get driverTrips {
    final d = currentDriver;
    if (d == null) return [];
    return _trips
        .where((t) => t.driver?.id == d.id && t.status == TripStatus.completed)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // ---------------------------------------------------------------------------
  // Demo data
  // ---------------------------------------------------------------------------

  void _seed() {
    const campus = 'Limkokwing University';
    _users.addAll(const [
      AppUser(
        id: 'USR-001',
        fullName: 'Zainab Jalloh',
        phone: '076123456',
        role: UserRole.passenger,
        campus: campus,
        universityId: '905006306',
        email: 'zainab@example.com',
      ),
      AppUser(
        id: 'USR-002',
        fullName: 'Ibrahim Kamara',
        phone: '077000111',
        role: UserRole.driver,
        campus: campus,
        universityId: '900000111',
      ),
      AppUser(
        id: 'USR-003',
        fullName: 'Campus Coordinator',
        phone: '088000999',
        role: UserRole.admin,
        campus: campus,
        universityId: '900000999',
      ),
    ]);
    _passwords['076123456'] = 'kampus123';
    _passwords['077000111'] = 'driver123';
    _passwords['088000999'] = 'admin123';

    _drivers.addAll(SampleData.drivers);
    _departures.addAll(SampleData.departures);

    final now = DateTime.now();
    _trips.addAll([
      Trip(
        id: 'KK-0981',
        passengerId: 'USR-001',
        pickup: 'Main Gate pickup point',
        destination: 'Jui',
        quote: FareCalculator.quote(vehicleType: VehicleType.taxi, distanceKm: 6),
        status: TripStatus.completed,
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        paymentMethod: 'Cash to driver',
        driver: SampleData.drivers[0],
        rating: 5,
        feedback: 'Very polite and on time.',
      ),
      Trip(
        id: 'KK-0975',
        passengerId: 'USR-001',
        pickup: 'Library standby point',
        destination: 'Lumley',
        quote: FareCalculator.quote(
          vehicleType: VehicleType.taxi,
          distanceKm: 14,
          mode: RideMode.shared,
          passengers: 3,
        ),
        status: TripStatus.completed,
        createdAt: now.subtract(const Duration(days: 3, hours: 5)),
        paymentMethod: 'Cash to driver',
        driver: SampleData.drivers[0],
      ),
      Trip(
        id: 'KK-0962',
        passengerId: 'USR-001',
        pickup: 'Main Gate pickup point',
        destination: 'Wellington',
        quote: FareCalculator.quote(vehicleType: VehicleType.kekeh, distanceKm: 9),
        status: TripStatus.cancelled,
        createdAt: now.subtract(const Duration(days: 6)),
        paymentMethod: 'Cash to driver',
      ),
    ]);

    _complaints.add(Complaint(
      id: 'CMP-0950',
      category: 'Lost item',
      description: 'Left a blue notebook in the taxi after the Jui trip on Monday.',
      createdAt: now.subtract(const Duration(days: 2)),
      reporterName: 'Zainab Jalloh',
      tripId: 'KK-0981',
    ));
  }
}
