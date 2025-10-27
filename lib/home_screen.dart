import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'state/app_state.dart';
import 'login_screen.dart';
import 'roadside_repair_screen.dart';
import 'mechanic_login_screen.dart';
import 'towing_service_screen.dart';
import 'home_service_screen.dart';
import 'profile_screen.dart';
import 'search_results_screen.dart';
import 'my_requests_screen.dart';
import 'widgets/trial_status_banner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const String routeName = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    _requestLocationPermission();
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  
  Future<void> _requestLocationPermission() async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      // Location permission granted
      // Permission granted - proceed with location services
    } else {
      // Handle permission denied
      // Permission denied - show appropriate UI or request again
    }
  }
  
  void _performSearch() {
    if (_searchController.text.trim().isNotEmpty) {
      Navigator.pushNamed(
        context,
        SearchResultsScreen.routeName,
        arguments: _searchController.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return Scaffold(
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(64),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.location_pin),
                          label: const Text('Your location'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.15),
                            foregroundColor: Theme.of(context).colorScheme.onSecondaryContainer,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: _roundIcon(context, Icons.person_rounded),
                      onSelected: (value) async {
                        if (value == 'logout') {
                          await appState.logout();
                          if (context.mounted) {
                            Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
                          }
                        } else if (value == 'mechanic') {
                          Navigator.pushNamed(context, MechanicLoginScreen.routeName);
                        } else if (value == 'profile') {
                          Navigator.pushNamed(context, ProfileScreen.routeName);
                        } else if (value == 'requests') {
                          Navigator.pushNamed(context, MyRequestsScreen.routeName);
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'profile',
                          child: Row(
                            children: [
                              const Icon(Icons.person_rounded),
                              const SizedBox(width: 8),
                              Text('Profile'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'requests',
                          child: Row(
                            children: [
                              const Icon(Icons.list_alt_rounded),
                              const SizedBox(width: 8),
                              Text('My Requests'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'mechanic',
                          child: Row(
                            children: [
                              const Icon(Icons.build_rounded),
                              const SizedBox(width: 8),
                              Text('Mechanic Login'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'logout',
                          child: Row(
                            children: [
                              const Icon(Icons.logout_rounded),
                              const SizedBox(width: 8),
                              Text('Logout'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Trial Status Banner
                  const TrialStatusBanner(),
                  const SizedBox(height: 16),
                  
                  // Welcome Card
                  _welcomeCard(context, appState.userName ?? 'User'),
                  const SizedBox(height: 16),
                  _serviceCard(context),
                  const SizedBox(height: 16),
                  _searchBar(context),
                  const SizedBox(height: 24),
                  Text(
                    'Book a service',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _serviceTypeCard(
                        context,
                        title: 'Roadside repair',
                        icon: Icons.home_repair_service_rounded,
                        onTap: () => Navigator.pushNamed(context, RoadsideRepairScreen.routeName),
                      ),
                      const SizedBox(width: 12),
                      _serviceTypeCard(
                        context,
                        title: 'Towing',
                        icon: Icons.local_shipping_rounded,
                        onTap: () => Navigator.pushNamed(context, TowingServiceScreen.routeName),
                      ),
                      const SizedBox(width: 12),
                      _serviceTypeCard(
                        context,
                        title: 'Home service',
                        icon: Icons.handyman_rounded,
                        onTap: () => Navigator.pushNamed(context, HomeServiceScreen.routeName),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }


  Widget _welcomeCard(BuildContext context, String userName) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Text(
                userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back, $userName!',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'How can we help you today?',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roundIcon(BuildContext context, IconData icon) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 6))],
      ),
      child: IconButton(onPressed: () {}, icon: Icon(icon)),
    );
  }

  Widget _serviceCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Get services from your location',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Find trusted providers around you in minutes.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
              child: const Text('Find services'),
            )
          ],
        ),
      ),
    );
  }

  Widget _searchBar(BuildContext context) {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Search services, providers... ',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: IconButton(
          icon: const Icon(Icons.search_rounded),
          onPressed: _performSearch,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
      ),
      onSubmitted: (_) => _performSearch(),
    );
  }

  Widget _serviceTypeCard(BuildContext context, {required String title, required IconData icon, VoidCallback? onTap}) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          height: 110,
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 8))],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36),
              const SizedBox(height: 10),
              Text(title, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}


