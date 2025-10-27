import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:url_launcher/url_launcher.dart';
import 'request_service_screen.dart';
import 'services/location_service.dart';
import 'widgets/location_picker_widget.dart';
import 'widgets/mechanic_card.dart';

class TowingServiceScreen extends StatefulWidget {
  const TowingServiceScreen({super.key});

  static const String routeName = '/towing-service';

  @override
  State<TowingServiceScreen> createState() => _TowingServiceScreenState();
}

class _TowingServiceScreenState extends State<TowingServiceScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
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
      Position? position = await LocationService.getCurrentLocation();
      if (position != null) {
        String? address = await LocationService.getAddressFromCoordinates(
          position.latitude,
          position.longitude,
        );
        
        setState(() {
          _currentPosition = position;
          _currentAddress = address ?? 'Unknown location';
        });
        
        await _loadNearbyTowingServices();
      } else {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unable to get location. Please check permissions.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error getting location: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showLocationSelectionDialog() async {
    final result = await showDialog(
      context: context,
      builder: (context) => LocationPickerWidget(
        initialAddress: _currentAddress,
        initialPosition: _currentPosition,
        onLocationSelected: (position, address) {
          setState(() {
            _currentPosition = position;
            _currentAddress = address;
            _isLoading = true;
          });
          _loadNearbyTowingServices();
        },
      ),
    );
  }

  Future<void> _loadNearbyTowingServices() async {
    if (_currentPosition == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('mechanics')
          .where('isAvailable', isEqualTo: true)
          .get();

      List<Map<String, dynamic>> services = [];
      
      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final location = data['location'] as Map<String, dynamic>?;
        
        // Filter for towing services
        final serviceType = data['serviceType'] ?? '';
        if (!serviceType.toLowerCase().contains('tow')) {
          continue;
        }
        
        if (location != null) {
          final double mechanicLat = location['latitude'] as double;
          final double mechanicLng = location['longitude'] as double;
          
          // Calculate distance using Haversine formula
          final double distance = LocationService.calculateDistance(
            _currentPosition!.latitude,
            _currentPosition!.longitude,
            mechanicLat,
            mechanicLng,
          );
          
          // Only show services within 50km radius
          if (distance <= 50) {
            services.add({
              'id': doc.id,
              'name': data['fullName'] ?? '',
              'garageName': data['garageName'] ?? '',
              'serviceType': serviceType,
              'workingHours': data['workingHours'] ?? '',
              'rating': (data['rating'] ?? 0.0).toDouble(),
              'totalRatings': data['totalRatings'] ?? 0,
              'contactNumber': data['contactNumber'] ?? '',
              'profileImageUrl': data['profileImageUrl'],
              'address': location['address'] ?? '',
              'distance': distance,
              'latitude': mechanicLat,
              'longitude': mechanicLng,
            });
          }
        }
      }
      
      // Sort by distance
      services.sort((a, b) => (a['distance'] as double).compareTo(b['distance'] as double));
      
      setState(() {
        _nearbyTowingServices = services;
        _isLoading = false;
      });
    } catch (e) {
      // Error loading services
      setState(() => _isLoading = false);
    }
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
                    IconButton(
                      onPressed: _showLocationSelectionDialog,
                      icon: const Icon(Icons.edit_location, color: Colors.teal),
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
                              return MechanicCard(
                                mechanic: service,
                                onRequestService: () {
                                  Navigator.pushNamed(
                                    context,
                                    RequestServiceScreen.routeName,
                                    arguments: service,
                                  );
                                },
                                onGetDirections: () => _openDirections(service),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openDirections(Map<String, dynamic> service) async {
    final lat = service['latitude'] as double?;
    final lng = service['longitude'] as double?;
    
    if (lat != null && lng != null) {
      final url = 'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng';
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open directions'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}
