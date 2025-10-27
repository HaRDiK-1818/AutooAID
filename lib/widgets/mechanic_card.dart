import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'location_service.dart';

class MechanicCard extends StatelessWidget {
  final Map<String, dynamic> mechanic;
  final VoidCallback onRequestService;
  final VoidCallback? onGetDirections;

  const MechanicCard({
    super.key,
    required this.mechanic,
    required this.onRequestService,
    this.onGetDirections,
  });

  @override
  Widget build(BuildContext context) {
    final distance = mechanic['distance'] as double? ?? 0.0;
    final rating = mechanic['rating'] as double? ?? 0.0;
    final totalRatings = mechanic['totalRatings'] as int? ?? 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with avatar and basic info
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  backgroundImage: mechanic['profileImageUrl'] != null
                      ? NetworkImage(mechanic['profileImageUrl'])
                      : null,
                  child: mechanic['profileImageUrl'] == null
                      ? Text(
                          mechanic['name']?.toString().isNotEmpty == true
                              ? mechanic['name'][0].toUpperCase()
                              : 'M',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mechanic['garageName'] ?? 'Unknown Garage',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        mechanic['name'] ?? 'Unknown Mechanic',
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
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green),
                      ),
                      child: Text(
                        LocationService.formatDistance(distance),
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          rating.toStringAsFixed(1),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          ' ($totalRatings)',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Service details
            Row(
              children: [
                Icon(Icons.build_rounded, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    mechanic['serviceType'] ?? 'General Service',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ),
                Icon(Icons.access_time_rounded, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  mechanic['workingHours'] ?? 'N/A',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            // Address
            Row(
              children: [
                Icon(Icons.location_on_rounded, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    mechanic['address'] ?? 'Location not available',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onRequestService,
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('Request Service'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (onGetDirections != null)
                  ElevatedButton.icon(
                    onPressed: onGetDirections,
                    icon: const Icon(Icons.directions_rounded),
                    label: const Text('Directions'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
