import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/chargespot_models.dart';
import '../services/chargespot_service.dart';
import 'login_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final ChargeSpotService service;
  const AdminDashboardScreen({super.key, required this.service});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  void _openAddStationDialog() {
    final nameCtrl = TextEditingController();
    final locCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '0.45');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151F32),
        title: const Text('Add New Charging Station'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Station Name')),
            const SizedBox(height: 10),
            TextField(controller: locCtrl, decoration: const InputDecoration(labelText: 'Location / District')),
            const SizedBox(height: 10),
            TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Rate per kWh (SAR)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black),
            onPressed: () {
              if (nameCtrl.text.isNotEmpty && locCtrl.text.isNotEmpty) {
                widget.service.addStation(nameCtrl.text, locCtrl.text, 3.5, '24/7', double.tryParse(priceCtrl.text) ?? 0.45);
                Navigator.pop(ctx);
                setState(() {});
              }
            },
            child: const Text('Create Station'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalRevenue = widget.service.getTotalRevenue();
    final totalEnergy = widget.service.getTotalEnergyDelivered();
    final totalSessions = widget.service.reservations.where((r) => r.status == ReservationStatus.completed).length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1120),
        title: const Row(
          children: [
            Icon(Icons.analytics, color: Color(0xFF38BDF8)),
            SizedBox(width: 8),
            Text('ChargeSpot Admin Console', style: TextStyle(fontWeight: FontWeight.bold)),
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
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF00E676),
        foregroundColor: Colors.black,
        onPressed: _openAddStationDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Station', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _kpiCard('Revenue', '${totalRevenue.toStringAsFixed(2)} SAR', Icons.payments, const Color(0xFF00E676)),
                const SizedBox(width: 10),
                _kpiCard('Energy', '${totalEnergy.toStringAsFixed(1)} kWh', Icons.bolt, const Color(0xFF38BDF8)),
                const SizedBox(width: 10),
                _kpiCard('Sessions', '$totalSessions', Icons.check_circle, Colors.amber),
              ],
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Weekly Station Utilization (kWh)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 160,
                      child: BarChart(
                        BarChartData(
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(show: false),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (val, _) {
                                  const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
                                  return Text(days[val.toInt() % 7], style: const TextStyle(fontSize: 11, color: Colors.white60));
                                },
                              ),
                            ),
                          ),
                          barGroups: [
                            _bar(0, 45),
                            _bar(1, 68),
                            _bar(2, 52),
                            _bar(3, 85),
                            _bar(4, 95),
                            _bar(5, 74),
                            _bar(6, 60 + totalEnergy),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('IoT Charger Status & Station Control', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...widget.service.stations.map((station) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${station.name} (${station.stationId})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        TextButton.icon(
                          icon: const Icon(Icons.add_circle, color: Color(0xFF00E676), size: 18),
                          label: const Text('Add Charger', style: TextStyle(color: Color(0xFF00E676))),
                          onPressed: () {
                            widget.service.addChargerToStation(station.stationId, 'CCS', 150);
                            setState(() {});
                          },
                        ),
                      ],
                    ),
                    Text('${station.location} • ${station.pricePerKwh} SAR/kWh', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    const Divider(color: Colors.white12),
                    ...station.chargers.map((charger) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('${charger.chargerId} • ${charger.connectorType} (${charger.powerKw} kW)'),
                      trailing: DropdownButton<ChargerStatus>(
                        dropdownColor: const Color(0xFF151F32),
                        value: charger.status,
                        items: ChargerStatus.values.map((st) => DropdownMenuItem(value: st, child: Text(st.name.toUpperCase(), style: const TextStyle(fontSize: 12)))).toList(),
                        onChanged: (newSt) {
                          if (newSt != null) {
                            widget.service.updateChargerStatus(station.stationId, charger.chargerId, newSt);
                            setState(() {});
                          }
                        },
                      ),
                    )),
                  ],
                ),
              ),
            )),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _bar(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: const Color(0xFF00E676),
          width: 16,
          borderRadius: BorderRadius.circular(6),
        ),
      ],
    );
  }

  Widget _kpiCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 8),
              Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              Text(title, style: const TextStyle(fontSize: 11, color: Colors.white60)),
            ],
          ),
        ),
      ),
    );
  }
}