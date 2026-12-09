import 'package:flutter_test/flutter_test.dart';
import 'package:kampuskar/models/enums.dart';
import 'package:kampuskar/services/fare_calculator.dart';
import 'package:kampuskar/utils/validators.dart';

void main() {
  group('FareCalculator (figures from the KampusKar proposal)', () {
    test('6 km journey prices', () {
      expect(FareCalculator.quote(vehicleType: VehicleType.kekeh, distanceKm: 6).total, 51);
      expect(FareCalculator.quote(vehicleType: VehicleType.taxi, distanceKm: 6).total, 85);
      expect(FareCalculator.quote(vehicleType: VehicleType.privateCar, distanceKm: 6).total, 124);
    });

    test('5% commission on an SLE 85 taxi ride', () {
      final q = FareCalculator.quote(vehicleType: VehicleType.taxi, distanceKm: 6);
      expect(q.commission, 4.25);
      expect(q.driverShare, 80.75);
    });

    test('shared taxi split between three passengers', () {
      final q = FareCalculator.quote(
        vehicleType: VehicleType.taxi,
        distanceKm: 6,
        mode: RideMode.shared,
        passengers: 3,
      );
      expect(q.perPassenger, 28.33);
    });

    test('shared passengers are limited to safe seats', () {
      final q = FareCalculator.quote(
        vehicleType: VehicleType.kekeh,
        distanceKm: 6,
        mode: RideMode.shared,
        passengers: 9,
      );
      expect(q.passengers, VehicleType.kekeh.seats);
    });

    test('minimum fare applies to very short trips', () {
      final q = FareCalculator.quote(vehicleType: VehicleType.taxi, distanceKm: 0.2);
      expect(q.total, FareCalculator.minimumFare(VehicleType.taxi));
    });
  });

  group('Validators', () {
    test('Sierra Leone phone numbers', () {
      expect(Validators.phone('076123456'), isNull);
      expect(Validators.phone('+232 76 123 456'), isNull);
      expect(Validators.phone('12345'), isNotNull);
      expect(Validators.normalisePhone('+232 76 123 456'), '076123456');
    });

    test('password strength and confirmation', () {
      expect(Validators.password('short1'), isNotNull);
      expect(Validators.password('onlyletters'), isNotNull);
      expect(Validators.password('kampus123'), isNull);
      final confirm = Validators.confirmPassword(() => 'kampus123');
      expect(confirm('kampus124'), 'Passwords do not match');
      expect(confirm('kampus123'), isNull);
    });

    test('student ID, distance and plate number', () {
      expect(Validators.universityId('905006306'), isNull);
      expect(Validators.universityId('90500'), isNotNull);
      expect(Validators.distanceKm('6'), isNull);
      expect(Validators.distanceKm('0.1'), isNotNull);
      expect(Validators.plateNumber('AKD 214'), isNull);
      expect(Validators.plateNumber('hello'), isNotNull);
    });
  });
}
