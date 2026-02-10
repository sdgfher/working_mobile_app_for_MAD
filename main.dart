import 'package:flutter/material.dart';
import '../pages/login_page.dart';
import '../pages/register_page.dart';
import '../pages/home_page.dart';
import '../pages/smart_route_planning_page.dart';
import '../pages/route_results_page.dart';
import '../pages/energy_estimation_page.dart';
import '../pages/journey_summary_page.dart';
import '../pages/carbon_tracking_page.dart';
import '../pages/carbon_visualization_page.dart';
import '../pages/eco_recommendations_page.dart';
import '../pages/profile_page.dart';
import '../pages/about_page.dart';
import '../pages/company_info_page.dart';
import '../services/auth_service.dart';
import '../service/journey_service.dart';
import '../pages/statistics_visualization_page.dart';
import '../pages/charging_station_finder_page.dart';
import '../pages/weather_range_prediction_page.dart';
import '../pages/gamification_leaderboard_page.dart';
import '../pages/smart_charging_scheduler_page.dart';
import '../pages/ai_driving_coach_page.dart';
import '../pages/forgot_password_page.dart';

void main() {
  // Initialize services
  _initializeServices();

  runApp(const EcoVoltApp());
}

/// Initialize singleton services
void _initializeServices() {
  // Initialize AuthService
  final authService = AuthService();

  // Initialize JourneyService
  final journeyService = JourneyService();

  // Optional: Initialize with sample data for testing
  // Uncomment the line below to add sample journeys
  // journeyService.initializeSampleData();

  debugPrint('✅ Services initialized successfully');
  debugPrint(
      '   - AuthService: ${authService.isAuthenticated ? "Authenticated" : "Not authenticated"}');
  debugPrint(
      '   - JourneyService: ${journeyService.totalJourneys} journeys loaded');
}

class EcoVoltApp extends StatelessWidget {
  const EcoVoltApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoVolt',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: const Color(0xFFE5E5E5),
        fontFamily: 'Roboto',

        // App Bar Theme
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.green.shade700,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),

        // Elevated Button Theme
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green.shade700,
            foregroundColor: Colors.white,
            elevation: 2,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),

        // Text Button Theme
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: Colors.green.shade700,
          ),
        ),

        // Outlined Button Theme
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.green.shade700,
            side: BorderSide(color: Colors.green.shade700, width: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),

        // Input Decoration Theme
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.green.shade700, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
        ),

        // Card Theme
        cardTheme: CardTheme(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.symmetric(vertical: 8),
        ),

        // Dialog Theme
        dialogTheme: DialogTheme(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 8,
        ),

        // Snackbar Theme
        snackBarTheme: SnackBarThemeData(
          backgroundColor: Colors.green.shade700,
          contentTextStyle: const TextStyle(color: Colors.white),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),

      // Initial route
      initialRoute: '/login',

      // Route definitions
      routes: {
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/home': (context) => const HomePage(),
        '/smart-route': (context) => const SmartRoutePlanningPage(),
        '/route-results': (context) => const RouteResultsPage(),
        '/energy-estimation': (context) => const EnergyEstimationPage(),
        '/journey-summary': (context) => const JourneySummaryPage(),
        '/carbon-tracking': (context) => const CarbonTrackingPage(),
        '/carbon-visualization': (context) => const CarbonVisualizationPage(),
        '/eco-recommendations': (context) => const EcoRecommendationsPage(),
        '/profile': (context) => const ProfilePage(),
        '/about': (context) => const AboutPage(),
        '/company-info': (context) => const CompanyInfoPage(),
        '/statistics-visualization': (context) =>
            const StatisticsVisualizationPage(),
        '/charging-stations': (context) => const ChargingStationFinderPage(),
        '/weather-range': (context) => const WeatherRangePredictionPage(),
        '/gamification': (context) => const GamificationLeaderboardPage(),
        '/smart-charging': (context) => const SmartChargingSchedulerPage(),
        '/ai-coach': (context) => const AIDrivingCoachPage(),
        './forgot-password': (context) => const ForgotPasswordPage(),
      },

      // Handle unknown routes
      onUnknownRoute: (settings) {
        return MaterialPageRoute(
          builder: (context) => Scaffold(
            appBar: AppBar(
              title: const Text('Page Not Found'),
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red.shade400,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '404 - Page Not Found',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Route: ${settings.name}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, '/login');
                    },
                    icon: const Icon(Icons.home),
                    label: const Text('Go to Login'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
