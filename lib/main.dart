import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'state/app_state.dart';
import 'start_screen.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import 'service_listing_screen.dart';
import 'detail_screen.dart';
import 'signup_type_screen.dart';
import 'register_user_screen.dart';
import 'forgot_password_screen.dart';
import 'mechanic_login_screen.dart';
import 'register_mechanic_screen.dart';
import 'mechanic_dashboard_screen.dart';
import 'roadside_repair_screen.dart';
import 'request_service_screen.dart';
import 'towing_service_screen.dart';
import 'home_service_screen.dart';
import 'profile_screen.dart';
import 'search_results_screen.dart';
import 'my_requests_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase only if not already initialized
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Firebase already initialized, continue
  }
  
  // Firebase initialized successfully
  
  runApp(const AutoAidApp());
}

class AutoAidApp extends StatelessWidget {
  const AutoAidApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData baseLight = ThemeData.light(useMaterial3: true);
    final ThemeData baseDark = ThemeData.dark(useMaterial3: true);

    final ThemeData lightTheme = baseLight.copyWith(
      colorScheme: baseLight.colorScheme.copyWith(
        primary: Colors.teal,
        secondary: Colors.tealAccent,
      ),
      scaffoldBackgroundColor: const Color(0xFFF7F7F7),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          elevation: 3,
        ),
      ),
      cardTheme: const CardThemeData(
        elevation: 4,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );

    final ThemeData darkTheme = baseDark.copyWith(
      colorScheme: baseDark.colorScheme.copyWith(
        primary: Colors.tealAccent,
        secondary: Colors.teal,
      ),
      scaffoldBackgroundColor: const Color(0xFF101214),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          elevation: 3,
        ),
      ),
      cardTheme: const CardThemeData(
        elevation: 4,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1C1F22),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );

    return ChangeNotifierProvider(
      create: (context) => AppState(),
      child: MaterialApp(
        title: 'AUTOAID',
        debugShowCheckedModeBanner: false,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: ThemeMode.system,
        initialRoute: StartScreen.routeName,
      routes: {
        StartScreen.routeName: (_) => const StartScreen(),
        LoginScreen.routeName: (_) => const LoginScreen(),
        HomeScreen.routeName: (_) => const HomeScreen(),
        ServiceListingScreen.routeName: (_) => const ServiceListingScreen(),
        DetailScreen.routeName: (_) => const DetailScreen(),
        SignupTypeScreen.routeName: (_) => const SignupTypeScreen(),
        RegisterUserScreen.routeName: (_) => const RegisterUserScreen(),
        ForgotPasswordScreen.routeName: (_) => const ForgotPasswordScreen(),
        MechanicLoginScreen.routeName: (_) => const MechanicLoginScreen(),
        RegisterMechanicScreen.routeName: (_) => const RegisterMechanicScreen(),
        MechanicDashboardScreen.routeName: (_) => const MechanicDashboardScreen(),
        RoadsideRepairScreen.routeName: (_) => const RoadsideRepairScreen(),
        RequestServiceScreen.routeName: (_) => const RequestServiceScreen(),
        TowingServiceScreen.routeName: (_) => const TowingServiceScreen(),
        HomeServiceScreen.routeName: (_) => const HomeServiceScreen(),
        ProfileScreen.routeName: (_) => const ProfileScreen(),
        SearchResultsScreen.routeName: (_) => const SearchResultsScreen(),
        MyRequestsScreen.routeName: (_) => const MyRequestsScreen(),
      },
      ),
    );
  }
}
