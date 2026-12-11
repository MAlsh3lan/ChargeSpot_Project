import 'package:flutter/material.dart';
import '../models/chargespot_models.dart';
import '../services/chargespot_service.dart';
import 'driver_home_screen.dart';
import 'admin_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  final ChargeSpotService service;
  const LoginScreen({super.key, required this.service});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _carModelController = TextEditingController();
  String _selectedConnector = 'CCS';
  bool _isRegister = false;

  void _submit() {
    if (_isRegister) {
      if (_nameController.text.isEmpty ||
          _emailController.text.isEmpty ||
          _passwordController.text.isEmpty ||
          _carModelController.text.isEmpty) {
        _showMessage('Please fill all required fields.');
        return;
      }
      final error = widget.service.registerDriver(
        _nameController.text,
        _emailController.text,
        _passwordController.text,
        _carModelController.text,
        _selectedConnector,
      );
      if (error != null) {
        _showMessage(error);
        return;
      }
      _navigateByRole();
    } else {
      final success = widget.service.login(_emailController.text, _passwordController.text);
      if (!success) {
        _showMessage('Invalid credentials or suspended account.');
        return;
      }
      _navigateByRole();
    }
  }

  void _navigateByRole() {
    final user = widget.service.currentUser!;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => user.role == UserRole.admin
            ? AdminDashboardScreen(service: widget.service)
            : DriverHomeScreen(service: widget.service),
      ),
    );
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.4),
            radius: 1.2,
            colors: [Color(0xFF132A3A), Color(0xFF0B1120)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00E676).withOpacity(0.12),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF00E676).withOpacity(0.4)),
                        ),
                        child: const Icon(Icons.bolt_rounded, size: 48, color: Color(0xFF00E676)),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'ChargeSpot',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isRegister ? 'Register Your EV Profile' : 'Smart EV Charging Station Platform',
                        style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13),
                      ),
                      const SizedBox(height: 24),
                      if (_isRegister) ...[
                        TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline)),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextField(
                        controller: _emailController,
                        decoration: const InputDecoration(labelText: 'Email Address', prefixIcon: Icon(Icons.email_outlined)),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock_outline)),
                      ),
                      if (_isRegister) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _carModelController,
                          decoration: const InputDecoration(labelText: 'EV Model (e.g., Lucid Air)', prefixIcon: Icon(Icons.directions_car_outlined)),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _selectedConnector,
                          decoration: const InputDecoration(labelText: 'Plug Connector', prefixIcon: Icon(Icons.electrical_services)),
                          items: ['CCS', 'Type 2', 'CHAdeMO'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                          onChanged: (val) => setState(() => _selectedConnector = val!),
                        ),
                      ],
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00E676),
                            foregroundColor: const Color(0xFF0B1120),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          child: Text(_isRegister ? 'Create Account' : 'Sign In'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => setState(() => _isRegister = !_isRegister),
                        child: Text(
                          _isRegister ? 'Already have an account? Sign In' : 'New Driver? Create an Account',
                          style: const TextStyle(color: Color(0xFF38BDF8)),
                        ),
                      ),
                      const Divider(height: 28, color: Colors.white12),
                      Text('INSTANT DEMO ACCESS', style: TextStyle(fontSize: 11, letterSpacing: 1.2, color: Colors.white.withOpacity(0.45))),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                _emailController.text = 'driver@chargespot.com';
                                _passwordController.text = '123';
                                _submit();
                              },
                              icon: const Icon(Icons.directions_car, size: 18),
                              label: const Text('Driver App'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF00E676),
                                side: BorderSide(color: const Color(0xFF00E676).withOpacity(0.4)),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                _emailController.text = 'admin@chargespot.com';
                                _passwordController.text = '123';
                                _submit();
                              },
                              icon: const Icon(Icons.admin_panel_settings, size: 18),
                              label: const Text('Admin Panel'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF38BDF8),
                                side: BorderSide(color: const Color(0xFF38BDF8).withOpacity(0.4)),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}