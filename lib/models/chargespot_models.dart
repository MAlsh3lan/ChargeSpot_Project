enum UserRole { driver, admin }

enum ChargerStatus { available, inUse, reserved, outOfService }

enum ReservationStatus { confirmed, active, completed, cancelled }

class User {
  final String userId;
  final String name;
  final String email;
  final String password;
  final UserRole role;
  String accountStatus;

  User({
    required this.userId,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.accountStatus = 'Active',
  });
}

class Vehicle {
  final String vehicleId;
  final String userId;
  final String model;
  final String connectorType;

  Vehicle({
    required this.vehicleId,
    required this.userId,
    required this.model,
    required this.connectorType,
  });
}

class Charger {
  final String chargerId;
  final String stationId;
  final String connectorType;
  final double powerKw;
  ChargerStatus status;

  Charger({
    required this.chargerId,
    required this.stationId,
    required this.connectorType,
    required this.powerKw,
    this.status = ChargerStatus.available,
  });
}

class Station {
  final String stationId;
  final String name;
  final String location;
  final double distanceKm;
  final String operatingHours;
  final double pricePerKwh;
  final List<Charger> chargers;

  Station({
    required this.stationId,
    required this.name,
    required this.location,
    required this.distanceKm,
    required this.operatingHours,
    required this.pricePerKwh,
    required this.chargers,
  });

  List<Charger> getAvailableChargers() {
    return chargers.where((c) => c.status == ChargerStatus.available).toList();
  }
}

class Reservation {
  final String reservationId;
  final String userId;
  final String vehicleId;
  final String stationId;
  final String stationName;
  final String chargerId;
  final DateTime startTime;
  final DateTime endTime;
  ReservationStatus status;
  double energyKwh;
  double totalAmount;
  bool isPaid;

  Reservation({
    required this.reservationId,
    required this.userId,
    required this.vehicleId,
    required this.stationId,
    required this.stationName,
    required this.chargerId,
    required this.startTime,
    required this.endTime,
    this.status = ReservationStatus.confirmed,
    this.energyKwh = 0.0,
    this.totalAmount = 0.0,
    this.isPaid = false,
  });
}