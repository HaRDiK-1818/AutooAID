import 'package:flutter/material.dart';
import 'detail_screen.dart';

class ServiceListingScreen extends StatelessWidget {
  const ServiceListingScreen({super.key});

  static const String routeName = '/listing';

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> teamAutoAid = [
      {
        'name': 'Chari Automobiles',
        'location': 'Central Business District',
        'hours': '8:00 AM - 8:00 PM',
        'rating': '5.0',
      },
      {
        'name': 'Rapid Rescue Motors',
        'location': 'Kingsway Avenue',
        'hours': '24/7',
        'rating': '4.8',
      },
    ];

    final List<Map<String, String>> nearYou = [
      {
        'name': 'SwiftFix Garage',
        'location': 'Parklands',
        'hours': '9:00 AM - 6:00 PM',
        'rating': '4.6',
      },
      {
        'name': 'TowNow Services',
        'location': 'Westlands',
        'hours': '24/7',
        'rating': '4.7',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Roadside repair'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionHeader(context, 'Team AutoAid'),
          const SizedBox(height: 12),
          ...teamAutoAid.map((p) => ProviderCard(data: p)).toList(),
          const SizedBox(height: 24),
          _sectionHeader(context, 'Near you'),
          const SizedBox(height: 12),
          ...nearYou.map((p) => ProviderCard(data: p)).toList(),
        ],
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        TextButton(onPressed: () {}, child: const Text('see all')),
      ],
    );
  }
}

class ProviderCard extends StatelessWidget {
  const ProviderCard({super.key, required this.data});

  final Map<String, String> data;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.pushNamed(context, DetailScreen.routeName, arguments: data),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 8)),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.build_rounded, size: 36),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['name'] ?? '-',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded, size: 16),
                      const SizedBox(width: 4),
                      Expanded(child: Text(data['location'] ?? '-', overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.access_time_filled_rounded, size: 16),
                      const SizedBox(width: 4),
                      Text(data['hours'] ?? '-'),
                      const Spacer(),
                      _ratingStars(context, double.tryParse(data['rating'] ?? '0') ?? 0),
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _ratingStars(BuildContext context, double rating) {
    final int full = rating.floor();
    return Row(
      children: List.generate(5, (i) {
        return Icon(
          i < full ? Icons.star_rounded : Icons.star_border_rounded,
          color: Colors.amber,
          size: 18,
        );
      }),
    );
  }
}


