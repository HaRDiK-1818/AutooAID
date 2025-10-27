import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class TowingServiceScreen extends StatefulWidget {
  const TowingServiceScreen({super.key});

  static const String routeName = '/towing-service';

  @override
  State<TowingServiceScreen> createState() => _TowingServiceScreenState();
}

class _TowingServiceScreenState extends State<TowingServiceScreen> {
  Position? _currentPosition;
  String? _currentAddress;
  List<Map<String, dynamic>> _nearbyTowingServices = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => _isLoading = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() => _isLoading = false);
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      setState(() {
        _currentPosition = position;
      });

      // Get address from coordinates
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        setState(() {
          _currentAddress = '${place.locality}, ${place.administrativeArea}';
        });
      }

      await _loadNearbyTowingServices();
    } catch (e) {
      // Error getting location
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadNearbyTowingServices() async {
    if (_currentPosition == null) {
      setState(() => _isLoading = false);
      return;
    }

    // Mock data for towing services with coordinates
    List<Map<String, dynamic>> mockTowingServices = [
      {
        'id': 'towing_1',
        'name': 'Quick Tow Services',
        'company': 'Quick Tow Co.',
        'serviceType': 'Emergency Towing',
        'workingHours': '24/7',
        'rating': 4.8,
        'totalRatings': 156,
        'contactNumber': '+1-555-0123',
        'address': '123 Main St, Downtown',
        'latitude': _currentPosition!.latitude + 0.01, // Mock nearby location
        'longitude': _currentPosition!.longitude + 0.01,
        'pricePerMile': 3.50,
        'availability': true,
      },
      {
        'id': 'towing_2',
        'name': 'Reliable Recovery',
        'company': 'Reliable Recovery Inc.',
        'serviceType': 'Heavy Duty Towing',
        'workingHours': '6 AM - 10 PM',
        'rating': 4.6,
        'totalRatings': 89,
        'contactNumber': '+1-555-0456',
        'address': '456 Oak Ave, Midtown',
        'latitude': _currentPosition!.latitude + 0.02,
        'longitude': _currentPosition!.longitude - 0.01,
        'pricePerMile': 4.00,
        'availability': true,
      },
      {
        'id': 'towing_3',
        'name': 'Express Tow',
        'company': 'Express Tow Solutions',
        'serviceType': 'Light Vehicle Towing',
        'workingHours': '7 AM - 9 PM',
        'rating': 4.9,
        'totalRatings': 234,
        'contactNumber': '+1-555-0789',
        'address': '789 Pine St, Uptown',
        'latitude': _currentPosition!.latitude - 0.015,
        'longitude': _currentPosition!.longitude + 0.02,
        'pricePerMile': 3.25,
        'availability': false,
      },
    ];

    // Calculate real distances
    List<Map<String, dynamic>> servicesWithDistance = [];
    for (var service in mockTowingServices) {
      final double distance = Geolocator.distanceBetween(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        service['latitude'] as double,
        service['longitude'] as double,
      ) / 1000; // Convert to kilometers

      servicesWithDistance.add({
        ...service,
        'distance': distance,
      });
    }

    // Sort by distance
    servicesWithDistance.sort((a, b) => (a['distance'] as double).compareTo(b['distance'] as double));

    setState(() {
      _nearbyTowingServices = servicesWithDistance;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Towing Services'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0F1215), Color(0xFF1A1E22)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Location Card
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.green),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Your Location',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                          Text(
                            _currentAddress ?? 'Getting location...',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        _getCurrentLocation();
                        _loadNearbyTowingServices();
                      },
                      icon: const Icon(Icons.refresh, color: Colors.white),
                    ),
                  ],
                ),
              ),
              
              // Services List
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _nearbyTowingServices.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.local_shipping_rounded,
                                  size: 64,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No towing services available nearby',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Try expanding your search area or check back later',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: _nearbyTowingServices.length,
                            itemBuilder: (context, index) {
                              final service = _nearbyTowingServices[index];
                              return _buildTowingServiceCard(service);
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTowingServiceCard(Map<String, dynamic> service) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: const Icon(
                    Icons.local_shipping_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service['company'] ?? 'Unknown Company',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        service['name'] ?? 'Unknown Service',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          service['rating'].toStringAsFixed(1),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Text(
                      '${service['distance'].toStringAsFixed(1)} km away',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.build_rounded, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  service['serviceType'] ?? 'General Service',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
                const SizedBox(width: 16),
                Icon(Icons.access_time_rounded, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  service['workingHours'] ?? 'N/A',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.location_on_rounded, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    service['address'] ?? 'Location not available',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.attach_money_rounded, size: 16, color: Colors.green[600]),
                const SizedBox(width: 4),
                Text(
                  '\$${service['pricePerMile']}/mile',
                  style: TextStyle(color: Colors.green[600], fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: service['availability'] ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: service['availability'] ? Colors.green : Colors.red,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    service['availability'] ? 'Available' : 'Busy',
                    style: TextStyle(
                      color: service['availability'] ? Colors.green : Colors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: service['availability'] ? () {
                  // Navigate to request service screen
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Requesting service from ${service['company']}'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  service['availability'] ? 'Request Towing Service' : 'Currently Unavailable',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
