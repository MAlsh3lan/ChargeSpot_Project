import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/chargespot_models.dart';
import '../services/chargespot_service.dart';
import 'login_screen.dart';

class DriverHomeScreen extends StatefulWidget {
  final ChargeSpotService service;
  const DriverHomeScreen({super.key, required this.service});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  int _tabIndex = 0;
  String _searchQuery = '';
  String _connectorFilter = 'All';
  bool _onlyAvailable = false;

  Color _statusColor(ChargerStatus status) {
    switch (status) {
      case ChargerStatus.available:
        return const Color(0xFF00E676);
      case ChargerStatus.inUse:
        return const Color(0xFF38BDF8);
      case ChargerStatus.reserved:
        return Colors.amber;
      case ChargerStatus.outOfService:
        return Colors.redAccent;
    }
  }

  void _openBookingDialog(Station station, Charger charger) {
    final userVehicles = widget.service.getUserVehicles();
    if (userVehicles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add a vehicle in Profile first.')));
      return;
    }

    String selectedVehicleId = userVehicles.first.vehicleId;
    int durationHours = 1;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF151F32),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.ev_station, color: Color(0xFF00E676)),
              const SizedBox(width: 8),
              Text('Book ${charger.chargerId}'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(station.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('${charger.connectorType} • ${charger.powerKw} kW • ${station.pricePerKwh} SAR/kWh', style: const TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedVehicleId,
                decoration: const InputDecoration(labelText: 'Select EV'),
                items: userVehicles.map((v) => DropdownMenuItem(value: v.vehicleId, child: Text('${v.model} (${v.connectorType})'))).toList(),
                onChanged: (val) => setDialogState(() => selectedVehicleId = val!),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: durationHours,
                decoration: const InputDecoration(labelText: 'Duration'),
                items: [1, 2, 3].map((h) => DropdownMenuItem(value: h, child: Text('$h Hour(s)'))).toList(),
                onChanged: (val) => setDialogState(() => durationHours = val!),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black),
              onPressed: () {
                final now = DateTime.now();
                final error = widget.service.reserveCharger(
                  station: station,
                  charger: charger,
                  vehicleId: selectedVehicleId,
                  startTime: now,
                  endTime: now.add(Duration(hours: durationHours)),
                );
                Navigator.pop(ctx);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(error ?? '201 Created: Slot reserved successfully!'),
                    backgroundColor: error != null ? Colors.redAccent : const Color(0xFF00C853),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Confirm Slot', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _openPaymentDialog(Reservation res) {
    double kwh = 32.0;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF151F32),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Simulate Session & Checkout'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Booking ID: ${res.reservationId}', style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 16),
              Text('${kwh.toStringAsFixed(1)} kWh', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF00E676))),
              Slider(
                value: kwh,
                min: 5,
                max: 80,
                divisions: 15,
                activeColor: const Color(0xFF00E676),
                onChanged: (val) => setDialogState(() => kwh = val),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black),
              onPressed: () {
                widget.service.simulateChargingAndPay(res.reservationId, kwh);
                Navigator.pop(ctx);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Payment Approved! Digital receipt issued.'), backgroundColor: Color(0xFF00C853), behavior: SnackBarBehavior.floating),
                );
              },
              child: const Text('Complete & Pay', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddVehicleDialog() {
    final modelCtrl = TextEditingController();
    String connector = 'CCS';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151F32),
        title: const Text('Register New EV'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: modelCtrl, decoration: const InputDecoration(labelText: 'Vehicle Model')),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: connector,
              items: ['CCS', 'Type 2', 'CHAdeMO'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => connector = val!,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black),
            onPressed: () {
              if (modelCtrl.text.isNotEmpty) {
                widget.service.addVehicle(modelCtrl.text, connector);
                Navigator.pop(ctx);
                setState(() {});
              }
            },
            child: const Text('Save EV'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.service.currentUser!;
    final filteredStations = widget.service.stations.where((s) {
      final matchesText = s.name.toLowerCase().contains(_searchQuery.toLowerCase()) || s.location.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesConnector = _connectorFilter == 'All' || s.chargers.any((c) => c.connectorType == _connectorFilter);
      final matchesAvail = !_onlyAvailable || s.getAvailableChargers().isNotEmpty;
      return matchesText && matchesConnector && matchesAvail;
    }).toList();

    final userReservations = widget.service.reservations.where((r) => r.userId == user.userId).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1120),
        title: Row(
          children: [
            const Icon(Icons.bolt, color: Color(0xFF00E676)),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ChargeSpot', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('Welcome, ${user.name}', style: const TextStyle(fontSize: 11, color: Colors.white60)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white70),
            onPressed: () {
              widget.service.logout();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen(service: widget.service)));
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          // Tab 0: Stations
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Column(
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'Search Riyadh hubs or districts...',
                        prefixIcon: Icon(Icons.search, color: Color(0xFF00E676)),
                      ),
                      onChanged: (val) => setState(() => _searchQuery = val),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ...['All', 'CCS', 'Type 2', 'CHAdeMO'].map((plug) => Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(plug == 'All' ? 'All Plugs' : plug),
                                  selected: _connectorFilter == plug,
                                  selectedColor: const Color(0xFF00E676),
                                  labelStyle: TextStyle(color: _connectorFilter == plug ? Colors.black : Colors.white),
                                  onSelected: (_) => setState(() => _connectorFilter = plug),
                                ),
                              )),
                          FilterChip(
                            label: const Text('Available Only'),
                            selected: _onlyAvailable,
                            selectedColor: const Color(0xFF38BDF8),
                            labelStyle: TextStyle(color: _onlyAvailable ? Colors.black : Colors.white),
                            onSelected: (val) => setState(() => _onlyAvailable = val),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  itemCount: filteredStations.length,
                  itemBuilder: (ctx, idx) {
                    final station = filteredStations[idx];
                    final availCount = station.getAvailableChargers().length;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00E676).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.ev_station, color: Color(0xFF00E676)),
                        ),
                        title: Text(station.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${station.location} • ${station.distanceKm} km • ${station.pricePerKwh} SAR/kWh\n$availCount of ${station.chargers.length} chargers free',
                            style: const TextStyle(color: Colors.white60, fontSize: 12),
                          ),
                        ),
                        children: station.chargers.map((charger) {
                          final isAvail = charger.status == ChargerStatus.available;
                          final color = _statusColor(charger.status);
                          return Container(
                            margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white.withOpacity(0.06)),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.power, color: color),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('${charger.chargerId} • ${charger.connectorType}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                      Text('${charger.powerKw} kW Fast Charge', style: const TextStyle(fontSize: 12, color: Colors.white54)),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                                  child: Text(charger.status.name.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: isAvail ? () => _openBookingDialog(station, charger) : null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF00E676),
                                    foregroundColor: Colors.black,
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                  ),
                                  child: const Text('Book', style: TextStyle(fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),

          // Tab 1: Bookings & Receipts
          userReservations.isEmpty
              ? const Center(child: Text('No active bookings or charging history.', style: TextStyle(color: Colors.white54)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: userReservations.length,
                  itemBuilder: (ctx, idx) {
                    final res = userReservations[idx];
                    final formattedDate = DateFormat('MMM d, hh:mm a').format(res.startTime);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(res.stationName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                Chip(
                                  label: Text(res.status.name.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                                  backgroundColor: res.isPaid ? const Color(0xFF00E676).withOpacity(0.2) : Colors.amber.withOpacity(0.2),
                                ),
                              ],
                            ),
                            Text('Charger: ${res.chargerId} • Time: $formattedDate', style: const TextStyle(color: Colors.white60, fontSize: 12)),
                            if (res.isPaid) ...[
                              const Divider(height: 20, color: Colors.white12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Energy: ${res.energyKwh} kWh', style: const TextStyle(color: Color(0xFF38BDF8))),
                                  Text('Paid: ${res.totalAmount} SAR', style: const TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold, fontSize: 16)),
                                ],
                              ),
                            ],
                            if (res.status == ReservationStatus.confirmed) ...[
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black),
                                      onPressed: () => _openPaymentDialog(res),
                                      icon: const Icon(Icons.bolt),
                                      label: const Text('Start Charge & Pay', style: TextStyle(fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  OutlinedButton(
                                    style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent),
                                    onPressed: () {
                                      widget.service.cancelReservation(res.reservationId);
                                      setState(() {});
                                    },
                                    child: const Text('Cancel'),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),

          // Tab 2: Profile & Garage
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: ListTile(
                    leading: const CircleAvatar(backgroundColor: Color(0xFF00E676), child: Icon(Icons.person, color: Colors.black)),
                    title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(user.email, style: const TextStyle(color: Colors.white60)),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('My Registered EVs', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black),
                      onPressed: _openAddVehicleDialog,
                      icon: const Icon(Icons.add),
                      label: const Text('Add EV'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView(
                    children: widget.service.getUserVehicles().map((v) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: const Icon(Icons.directions_car, color: Color(0xFF38BDF8), size: 32),
                        title: Text(v.model, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Supported Plug: ${v.connectorType}'),
                      ),
                    )).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF151F32),
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.ev_station), label: 'Stations'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Sessions'),
          NavigationDestination(icon: Icon(Icons.directions_car), label: 'My EVs'),
        ],
      ),
    );
  }
}