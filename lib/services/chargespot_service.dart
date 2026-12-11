import 'package:flutter/material.dart';
import '../models/chargespot_models.dart';

class ChargeSpotService extends ChangeNotifier {
  User? currentUser;

  final List<User> users = [
    User(
      userId: 'U01',
      name: 'Muhnnad Alshaalan',
      email: 'driver@chargespot.com',
      password: '123',
      role: UserRole.driver,
    ),
    User(
      userId: 'U02',
      name: 'System Admin',
      email: 'admin@chargespot.com',
      password: '123',
      role: UserRole.admin,
    ),
  ];

  final List<Vehicle> vehicles = [
    Vehicle(
      vehicleId: 'V01',
      userId: 'U01',
      model: 'Tesla Model 3',
      connectorType: 'CCS',
    ),
    Vehicle(
      vehicleId: 'V02',
      userId: 'U01',
      model: 'Lucid Air',
      connectorType: 'Type 2',
    ),
  ];

  final List<Station> stations = [
    Station(
      stationId: 'ST-01',
      name: 'King Abdullah Financial District (KAFD) Hub',
      location: 'Al Aqiq, Riyadh',
      distanceKm: 2.4,
      operatingHours: '24/7',
      pricePerKwh: 0.48,
      chargers: [
        Charger(chargerId: 'CHG-101', stationId: 'ST-01', connectorType: 'CCS', powerKw: 150, status: ChargerStatus.available),
        Charger(chargerId: 'CHG-102', stationId: 'ST-01', connectorType: 'Type 2', powerKw: 22, status: ChargerStatus.available),
        Charger(chargerId: 'CHG-103', stationId: 'ST-01', connectorType: 'CHAdeMO', powerKw: 50, status: ChargerStatus.inUse),
      ],
    ),
    Station(
      stationId: 'ST-02',
      name: 'Riyadh Front Fast Charge',
      location: 'Airport Road, Riyadh',
      distanceKm: 5.8,
      operatingHours: '06:00 AM - 12:00 AM',
      pricePerKwh: 0.42,
      chargers: [
        Charger(chargerId: 'CHG-201', stationId: 'ST-02', connectorType: 'CCS', powerKw: 120, status: ChargerStatus.available),
        Charger(chargerId: 'CHG-202', stationId: 'ST-02', connectorType: 'Type 2', powerKw: 22, status: ChargerStatus.outOfService),
      ],
    ),
    Station(
      stationId: 'ST-03',
      name: 'Al Malqa Plaza Station',
      location: 'Al Malqa, Riyadh',
      distanceKm: 1.2,
      operatingHours: '24/7',
      pricePerKwh: 0.50,
      chargers: [
        Charger(chargerId: 'CHG-301', stationId: 'ST-03', connectorType: 'CCS', powerKw: 180, status: ChargerStatus.available),
        Charger(chargerId: 'CHG-302', stationId: 'ST-03', connectorType: 'CCS', powerKw: 180, status: ChargerStatus.reserved),
      ],
    ),
  ];

  final List<Reservation> reservations = [];

  bool login(String email, String password) {
    try {
      final user = users.firstWhere(
        (u) => u.email.toLowerCase() == email.trim().toLowerCase() && u.password == password && u.accountStatus == 'Active',
      );
      currentUser = user;
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  String? registerDriver(String name, String email, String password, String carModel, String connectorType) {
    final exists = users.any((u) => u.email.toLowerCase() == email.trim().toLowerCase());
    if (exists) return 'Email already registered.';

    final newUserId = 'U0${users.length + 1}';
    final newUser = User(
      userId: newUserId,
      name: name,
      email: email.trim(),
      password: password,
      role: UserRole.driver,
    );
    users.add(newUser);
    vehicles.add(Vehicle(
      vehicleId: 'V0${vehicles.length + 1}',
      userId: newUserId,
      model: carModel,
      connectorType: connectorType,
    ));
    currentUser = newUser;
    notifyListeners();
    return null;
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }

  List<Vehicle> getUserVehicles() {
    if (currentUser == null) return [];
    return vehicles.where((v) => v.userId == currentUser!.userId).toList();
  }

  void addVehicle(String model, String connectorType) {
    if (currentUser == null) return;
    vehicles.add(Vehicle(
      vehicleId: 'V0${vehicles.length + 1}',
      userId: currentUser!.userId,
      model: model,
      connectorType: connectorType,
    ));
    notifyListeners();
  }

  String? reserveCharger({
    required Station station,
    required Charger charger,
    required String vehicleId,
    required DateTime startTime,
    required DateTime endTime,
  }) {
    if (currentUser == null) return 'Unauthorized: Please login.';
    if (charger.status == ChargerStatus.outOfService) {
      return '409 Conflict: Charger is currently Out of Service.';
    }

    final hasOverlap = reservations.any((r) =>
        r.chargerId == charger.chargerId &&
        (r.status == ReservationStatus.confirmed || r.status == ReservationStatus.active) &&
        startTime.isBefore(r.endTime) &&
        endTime.isAfter(r.startTime));

    if (hasOverlap || charger.status == ChargerStatus.reserved) {
      return '409 Conflict: Selected time slot is already booked.';
    }

    final res = Reservation(
      reservationId: 'RES-${100 + reservations.length + 1}',
      userId: currentUser!.userId,
      vehicleId: vehicleId,
      stationId: station.stationId,
      stationName: station.name,
      chargerId: charger.chargerId,
      startTime: startTime,
      endTime: endTime,
    );
    reservations.add(res);
    charger.status = ChargerStatus.reserved;
    notifyListeners();
    return null;
  }

  void cancelReservation(String reservationId) {
    final res = reservations.firstWhere((r) => r.reservationId == reservationId);
    res.status = ReservationStatus.cancelled;
    _releaseCharger(res.stationId, res.chargerId);
    notifyListeners();
  }

  void simulateChargingAndPay(String reservationId, double energyKwh) {
    final res = reservations.firstWhere((r) => r.reservationId == reservationId);
    final station = stations.firstWhere((s) => s.stationId == res.stationId);
    res.energyKwh = energyKwh;
    res.totalAmount = double.parse((energyKwh * station.pricePerKwh).toStringAsFixed(2));
    res.status = ReservationStatus.completed;
    res.isPaid = true;
    _releaseCharger(res.stationId, res.chargerId);
    notifyListeners();
  }

  void _releaseCharger(String stationId, String chargerId) {
    final station = stations.firstWhere((s) => s.stationId == stationId);
    final charger = station.chargers.firstWhere((c) => c.chargerId == chargerId);
    if (charger.status != ChargerStatus.outOfService) {
      charger.status = ChargerStatus.available;
    }
  }

  void addStation(String name, String location, double distanceKm, String hours, double pricePerKwh) {
    final newId = 'ST-0${stations.length + 1}';
    stations.add(Station(
      stationId: newId,
      name: name,
      location: location,
      distanceKm: distanceKm,
      operatingHours: hours,
      pricePerKwh: pricePerKwh,
      chargers: [
        Charger(
          chargerId: 'CHG-${stations.length + 1}01',
          stationId: newId,
          connectorType: 'CCS',
          powerKw: 150,
          status: ChargerStatus.available,
        ),
      ],
    ));
    notifyListeners();
  }

  void addChargerToStation(String stationId, String connectorType, double powerKw) {
    final station = stations.firstWhere((s) => s.stationId == stationId);
    station.chargers.add(Charger(
      chargerId: 'CHG-${station.stationId.split('-').last}0${station.chargers.length + 1}',
      stationId: stationId,
      connectorType: connectorType,
      powerKw: powerKw,
      status: ChargerStatus.available,
    ));
    notifyListeners();
  }

  void updateChargerStatus(String stationId, String chargerId, ChargerStatus newStatus) {
    final station = stations.firstWhere((s) => s.stationId == stationId);
    final charger = station.chargers.firstWhere((c) => c.chargerId == chargerId);
    charger.status = newStatus;
    notifyListeners();
  }

  double getTotalRevenue() {
    return reservations.where((r) => r.isPaid).fold(0.0, (sum, r) => sum + r.totalAmount);
  }

  double getTotalEnergyDelivered() {
    return reservations.where((r) => r.status == ReservationStatus.completed).fold(0.0, (sum, r) => sum + r.energyKwh);
  }
}