import 'package:flutter/material.dart';

class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({super.key});

  static const String routeName = '/search-results';

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  String _searchQuery = '';
  List<Map<String, dynamic>> _searchResults = [];
  bool _isLoading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String) {
      _searchQuery = args;
      _performSearch();
    }
  }

  void _performSearch() {
    setState(() {
      _isLoading = true;
    });

    // Mock search results - combining all service types
    List<Map<String, dynamic>> mockResults = [
      // Roadside Repair Services
      {
        'id': 'roadside_1',
        'name': 'Quick Fix Auto',
        'serviceType': 'Roadside Repair',
        'category': 'roadside',
        'rating': 4.8,
        'distance': 2.1,
        'address': '123 Main St',
        'availability': true,
        'description': 'Emergency roadside assistance and repairs',
      },
      {
        'id': 'roadside_2',
        'name': 'Mobile Mechanic Pro',
        'serviceType': 'Roadside Repair',
        'category': 'roadside',
        'rating': 4.6,
        'distance': 3.5,
        'address': '456 Oak Ave',
        'availability': true,
        'description': 'Professional mobile mechanic services',
      },
      // Towing Services
      {
        'id': 'towing_1',
        'name': 'Quick Tow Services',
        'serviceType': 'Towing',
        'category': 'towing',
        'rating': 4.8,
        'distance': 2.3,
        'address': '789 Pine St',
        'availability': true,
        'description': '24/7 emergency towing services',
      },
      {
        'id': 'towing_2',
        'name': 'Reliable Recovery',
        'serviceType': 'Towing',
        'category': 'towing',
        'rating': 4.6,
        'distance': 4.1,
        'address': '321 Elm St',
        'availability': false,
        'description': 'Heavy duty towing and recovery',
      },
      // Home Services
      {
        'id': 'home_1',
        'name': 'Smith Home Services',
        'serviceType': 'Home Service',
        'category': 'home',
        'rating': 4.9,
        'distance': 1.8,
        'address': '654 Maple Dr',
        'availability': true,
        'description': 'Plumbing, electrical, and general repairs',
      },
      {
        'id': 'home_2',
        'name': 'Garcia Handyman',
        'serviceType': 'Home Service',
        'category': 'home',
        'rating': 4.7,
        'distance': 3.2,
        'address': '987 Cedar Ln',
        'availability': true,
        'description': 'Carpentry, painting, and maintenance',
      },
    ];

    // Filter results based on search query
    List<Map<String, dynamic>> filteredResults = mockResults.where((service) {
      return service['name'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
             service['serviceType'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
             service['description'].toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    // Sort by distance
    filteredResults.sort((a, b) => (a['distance'] as double).compareTo(b['distance'] as double));

    setState(() {
      _searchResults = filteredResults;
      _isLoading = false;
    });
  }

  IconData _getServiceIcon(String category) {
    switch (category) {
      case 'roadside':
        return Icons.home_repair_service_rounded;
      case 'towing':
        return Icons.local_shipping_rounded;
      case 'home':
        return Icons.handyman_rounded;
      default:
        return Icons.build_rounded;
    }
  }

  Color _getServiceColor(String category) {
    switch (category) {
      case 'roadside':
        return Colors.blue;
      case 'towing':
        return Colors.orange;
      case 'home':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Search Results'),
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
              // Search Query Display
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded, color: Colors.white70),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Results for "$_searchQuery"',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '${_searchResults.length} found',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Results List
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _searchResults.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.search_off_rounded,
                                  size: 64,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No results found',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Try different keywords or check your spelling',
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
                            itemCount: _searchResults.length,
                            itemBuilder: (context, index) {
                              final service = _searchResults[index];
                              return _buildSearchResultCard(service);
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResultCard(Map<String, dynamic> service) {
    final category = service['category'] as String;
    final icon = _getServiceIcon(category);
    final color = _getServiceColor(category);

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
                  backgroundColor: color.withValues(alpha: 0.1),
                  child: Icon(
                    icon,
                    color: color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service['name'] ?? 'Unknown Service',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        service['serviceType'] ?? 'General Service',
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
            Text(
              service['description'] ?? 'No description available',
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 14,
              ),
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
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Requesting service from ${service['name']}'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  service['availability'] ? 'Request Service' : 'Currently Unavailable',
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
