import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../services/location_service.dart';
import '../audit/audit_step1_screen.dart';

class HomeScreen extends StatefulWidget {
  final String username;
  const HomeScreen({super.key, required this.username});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LocationService _locationService = LocationService();
  
  // Showroom Target: Tebet (Dummy Coordinates for Demo)
  final double _targetLat = -6.2263;
  final double _targetLng = 106.8546;
  
  String _statusMessage = "Mencari lokasi...";
  double? _distanceInMeters;
  bool _isWithinRadius = false;
  bool _isLoading = true;
  Position? _currentPosition;

  bool get _isAdmin => widget.username == 'auditor';

  @override
  void initState() {
    super.initState();
    _checkLocation();
  }

  Future<void> _checkLocation() async {
    setState(() => _isLoading = true);
    
    final position = await _locationService.getCurrentPosition();
    
    if (position != null) {
      // Calculate distance
      final distance = _locationService.getDistanceBetween(
        position.latitude, 
        position.longitude, 
        _targetLat, 
        _targetLng
      );

      // LOGIC: If Admin, always true. Else, check 50m radius.
      final bool gpsCheck = distance <= 50;
      final bool finalAccess = _isAdmin ? true : gpsCheck;

      setState(() {
        _currentPosition = position;
        _distanceInMeters = distance;
        _isWithinRadius = finalAccess; 
        
        if (_isAdmin) {
           _statusMessage = "Admin Mode: GPS Lock Bypass Active";
        } else {
           _statusMessage = gpsCheck 
              ? "Lokasi Terverifikasi (Jarak: ${distance.toStringAsFixed(1)}m)" 
              : "Anda terlalu jauh dari Showroom! (${distance.toStringAsFixed(1)}m)";
        }
        
        _isLoading = false;
      });
    } else {
      // If GPS fails but Admin, let them in anyway
      if (_isAdmin) {
         setState(() {
          _statusMessage = "GPS Error (Admin Bypass Active)";
          _isWithinRadius = true;
          _isLoading = false;
        });
      } else {
        setState(() {
          _statusMessage = "Gagal mendapatkan lokasi. Pastikan GPS aktif.";
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Showroom Audit Pro'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Location',
            onPressed: () => _checkLocation(),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.of(context).pushReplacementNamed('/login');
            },
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon Status
              Icon(
                _isWithinRadius ? Icons.location_on : Icons.location_off, 
                size: 80, 
                color: _isWithinRadius ? Colors.green : Colors.red
              ),
              const SizedBox(height: 20),
              
              Text(
                'Showroom Cabang Tebet',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              
              // Status Text
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _isWithinRadius ? Colors.green.shade50 : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _isWithinRadius ? Colors.green : Colors.red),
                ),
                child: Text(
                  _statusMessage,
                  style: TextStyle(
                    color: _isWithinRadius ? Colors.green.shade900 : Colors.red.shade900,
                    fontWeight: FontWeight.bold
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 10),
              
              if (_currentPosition != null)
                Text(
                  "Lat: ${_currentPosition!.latitude.toStringAsFixed(5)}, Lng: ${_currentPosition!.longitude.toStringAsFixed(5)}",
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),

              const SizedBox(height: 40),
              
              // Action Button
              ElevatedButton.icon(
                onPressed: (_isWithinRadius && !_isLoading) 
                    ? () {
                       Navigator.push(
                         context, 
                         MaterialPageRoute(builder: (context) => const AuditStep1Screen()),
                       );
                    } 
                    : null, // Disabled if outside radius
                icon: _isLoading 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
                    : const Icon(Icons.assignment),
                label: Text(_isLoading ? 'Checking GPS...' : 'Mulai Audit'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  textStyle: const TextStyle(fontSize: 18),
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  disabledForegroundColor: Colors.grey.shade600,
                ),
              ),
              
              // DEV OVERRIDE (For User Testing if GPS is weird)
              if (!_isWithinRadius && !_isLoading)
                Padding(
                  padding: const EdgeInsets.only(top: 20.0),
                  child: TextButton(
                    onPressed: () {
                      // Bypass for testing
                       Navigator.push(
                         context, 
                         MaterialPageRoute(builder: (context) => const AuditStep1Screen()),
                       );
                    },
                    child: const Text("(DEV ONLY) Bypass Radius Lock"),
                  ),
                )
            ],
          ),
        ),
      ),
    );
  }
}
