import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class HomeServiceScreen extends StatefulWidget {
  const HomeServiceScreen({super.key});

  static const String routeName = '/home-service';

  @override
  State<HomeServiceScreen> createState() => _HomeServiceScreenState();
}

class _HomeServiceScreenState extends State<HomeServiceScreen> {
  Position? _currentPosition;
  String? _currentAddress;
  List<Map<String, dynamic>> _nearbyHomeServices = [];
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

      await _loadNearbyHomeServices();
    } catch (e) {
      // Error getting location
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadNearbyHomeServices() async {
    if (_currentPosition == null) {
      setState(() => _isLoading = false);
      return;
    }

    // Mock data for home services with coordinates
    List<Map<String, dynamic>> mockHomeServices = [
      {
        'id': 'home_1',
        'name': 'John Smith',
        'company': 'Smith Home Services',
        'serviceType': 'Plumbing & Electrical',
        'workingHours': '8 AM - 6 PM',
        'rating': 4.9,
        'totalRatings': 187,
        'contactNumber': '+1-555-0123',
        'address': '123 Oak Street, Residential',
        'latitude': _currentPosition!.latitude + 0.008, // Mock nearby location
        'longitude': _currentPosition!.longitude + 0.008,
        'hourlyRate': 75.00,
        'availability': true,
        'services': ['Plumbing', 'Electrical', 'HVAC'],
      },
      {
        'id': 'home_2',
        'name': 'Maria Garcia',
        'company': 'Garcia Handyman',
        'serviceType': 'General Repairs',
        'workingHours': '7 AM - 7 PM',
        'rating': 4.7,
        'totalRatings': 142,
        'contactNumber': '+1-555-0456',
        'address': '456 Pine Avenue, Suburbs',
        'latitude': _currentPosition!.latitude + 0.015,
        'longitude': _currentPosition!.longitude - 0.012,
        'hourlyRate': 65.00,
        'availability': true,
        'services': ['Carpentry', 'Painting', 'General Repairs'],
      },
      {
        'id': 'home_3',
        'name': 'David Johnson',
        'company': 'Johnson Maintenance',
        'serviceType': 'HVAC Specialist',
        'workingHours': '9 AM - 5 PM',
        'rating': 4.8,
        'totalRatings': 203,
        'contactNumber': '+1-555-0789',
        'address': '789 Maple Drive, Downtown',
        'latitude': _currentPosition!.latitude - 0.02,
        'longitude': _currentPosition!.longitude + 0.018,
        'hourlyRate': 85.00,
        'availability': false,
        'services': ['HVAC', 'Air Conditioning', 'Heating'],
      },
      {
        'id': 'home_4',
        'name': 'Sarah Wilson',
        'company': 'Wilson Home Solutions',
        'serviceType': 'Cleaning & Maintenance',
        'workingHours': '6 AM - 8 PM',
        'rating': 4.6,
        'totalRatings': 98,
        'contactNumber': '+1-555-0321',
        'address': '321 Elm Court, Uptown',
        'latitude': _currentPosition!.latitude + 0.012,
        'longitude': _currentPosition!.longitude - 0.008,
        'hourlyRate': 55.00,
        'availability': true,
        'services': ['Cleaning', 'Maintenance', 'Organization'],
      },
    ];

    // Calculate real distances
    List<Map<String, dynamic>> servicesWithDistance = [];
    for (var service in mockHomeServices) {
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
      _nearbyHomeServices = servicesWithDistance;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Services'),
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
                        _loadNearbyHomeServices();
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
                    : _nearbyHomeServices.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.handyman_rounded,
                                  size: 64,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No home services available nearby',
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
                            itemCount: _nearbyHomeServices.length,
                            itemBuilder: (context, index) {
                              final service = _nearbyHomeServices[index];
                              return _buildHomeServiceCard(service);
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHomeServiceCard(Map<String, dynamic> service) {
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
                    Icons.handyman_rounded,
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
            // Services offered
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: (service['services'] as List<dynamic>? ?? [])
                  .map((serviceType) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          serviceType.toString(),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.attach_money_rounded, size: 16, color: Colors.green[600]),
                const SizedBox(width: 4),
                Text(
                  '\$${service['hourlyRate']}/hour',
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
                  service['availability'] ? 'Request Home Service' : 'Currently Unavailable',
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
