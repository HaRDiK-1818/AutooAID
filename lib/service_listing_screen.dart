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
        'image':
            'https://in.images.search.yahoo.com/images/view;_ylt=AwrKC_6kuOZoLXwpAVm9HAx.;_ylu=c2VjA3NyBHNsawNpbWcEb2lkA2FjYjcxM2JhZmFlMDc2MzZkM2YyYmIzNmZkMWQzYjg5BGdwb3MDMTIEaXQDYmluZw--?back=https%3A%2F%2Fin.images.search.yahoo.com%2Fsearch%2Fimages%3Fp%3Dautogaurage%2Bphoto%26ei%3DUTF-8%26type%3DE210IN714G0-E210IN714G0%26fr%3Dmcafee%26fr2%3Dp%253As%252Cv%253Ai%252Cm%253Asb-top%26tab%3Dorganic%26ri%3D12&w=1438&h=908&imgurl=mots-chippenham.co.uk%2Fwp-content%2Fuploads%2F2020%2F06%2Fautomotive-repair-two-garage-mechanics-working-on-vehicles-in-an-automotive-repair-shop-vehicles-up_t20_nREBrP.jpg&rurl=https%3A%2F%2Fguidedehartmunitioned.z21.web.core.windows.net%2Ffawzis-auto-repair.html&size=172KB&p=autogaurage+photo&oid=acb713bafae07636d3f2bb36fd1d3b89&fr2=p%3As%2Cv%3Ai%2Cm%3Asb-top&fr=mcafee&tt=Fawzi%26%2339%3Bs+Auto+Repair&b=0&ni=160&no=12&ts=&tab=organic&sigr=iQTd4jeBKeDP&sigb=5OpnKN3KY__a&sigi=uwh.FfnrildX&sigt=uwrGZO9WnO5U&.crumb=m4LRrkCkCx4&fr=mcafee&fr2=p%3As%2Cv%3Ai%2Cm%3Asb-top&type=E210IN714G0-E210IN714G0',
      },
      {
        'name': 'Rapid Rescue Motors',
        'location': 'Kingsway Avenue',
        'hours': '24/7',
        'rating': '4.8',
        'image':
            'https://tse4.mm.bing.net/th/id/OIP.qeMvnLe_uuRQJNw6BEg0agHaE8?pid=Api&P=0&h=180',
      },
    ];

    final List<Map<String, String>> nearYou = [
      {
        'name': 'SwiftFix Garage',
        'location': 'Parklands',
        'hours': '9:00 AM - 6:00 PM',
        'rating': '4.6',
        'image':
            'https://tse2.mm.bing.net/th/id/OIP.WwN3zFqtFgUL83HYGz7WrgHaEu?pid=Api&P=0&h=180',
      },
      {
        'name': 'TowNow Services',
        'location': 'Westlands',
        'hours': '24/7',
        'rating': '4.7',
        'image':
            'https://tse4.mm.bing.net/th/id/OIP.qeMvnLe_uuRQJNw6BEg0agHaE8?pid=Api&P=0&h=180',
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
          ...teamAutoAid.map((p) => ProviderCard(data: p)),
          const SizedBox(height: 24),
          _sectionHeader(context, 'Near you'),
          const SizedBox(height: 12),
          ...nearYou.map((p) => ProviderCard(data: p)),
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
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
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
      onTap: () =>
          Navigator.pushNamed(context, DetailScreen.routeName, arguments: data),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 12,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.2),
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
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded, size: 16),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          data['location'] ?? '-',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.access_time_filled_rounded, size: 16),
                      const SizedBox(width: 4),
                      Text(data['hours'] ?? '-'),
                      const Spacer(),
                      _ratingStars(
                        context,
                        double.tryParse(data['rating'] ?? '0') ?? 0,
                      ),
                    ],
                  ),
                ],
              ),
            ),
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
