import 'package:flutter/foundation.dart';
import '../models/journey.dart';

/// Journey Service
/// Manages saved journeys with CRUD operations
class JourneyService extends ChangeNotifier {
  // Singleton pattern
  static final JourneyService _instance = JourneyService._internal();
  factory JourneyService() => _instance;
  JourneyService._internal();

  // In-memory storage for journeys (sorted by timestamp, newest first)
  final List<Journey> _journeys = [];

  /// Get all journeys (sorted by newest first)
  List<Journey> get journeys => List.unmodifiable(_journeys);

  /// Get total number of journeys
  int get totalJourneys => _journeys.length;

  /// Get total distance traveled across all journeys
  double get totalDistance {
    return _journeys.fold(0.0, (sum, journey) => sum + journey.distance);
  }

  /// Get total energy consumed across all journeys
  double get totalEnergy {
    return _journeys.fold(0.0, (sum, journey) => sum + journey.energyConsumed);
  }

  /// Get total carbon saved across all journeys
  double get totalCarbonSaved {
    return _journeys.fold(0.0, (sum, journey) => sum + journey.carbonSaved);
  }

  /// Get equivalent trees planted (1 tree absorbs ~21.77 kg CO2 per year)
  double get treesEquivalent {
    return totalCarbonSaved / 21.77;
  }

  /// Add a new journey
  /// Returns the created journey
  Journey addJourney({
    required String startLocation,
    required String destination,
    required double vehicleEfficiency,
    required double batteryLevel,
    required double distance,
  }) {
    // Calculate energy and carbon
    final energyConsumed = Journey.calculateEnergy(distance, vehicleEfficiency);
    final carbonSaved = Journey.calculateCarbonSaved(distance);

    // Create journey
    final journey = Journey(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      startLocation: startLocation,
      destination: destination,
      vehicleEfficiency: vehicleEfficiency,
      batteryLevel: batteryLevel,
      distance: distance,
      energyConsumed: energyConsumed,
      carbonSaved: carbonSaved,
      timestamp: DateTime.now(),
    );

    // Add to list (at beginning for newest first)
    _journeys.insert(0, journey);

    // Notify listeners
    notifyListeners();

    return journey;
  }

  /// Get journey by ID
  Journey? getJourneyById(String id) {
    try {
      return _journeys.firstWhere((journey) => journey.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Delete journey by ID
  /// Returns true if deleted, false if not found
  bool deleteJourney(String id) {
    final initialLength = _journeys.length;
    _journeys.removeWhere((journey) => journey.id == id);

    if (_journeys.length < initialLength) {
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Clear all journeys
  void clearAllJourneys() {
    _journeys.clear();
    notifyListeners();
  }

  /// Get recent journeys (last N journeys)
  List<Journey> getRecentJourneys({int limit = 10}) {
    return _journeys.take(limit).toList();
  }

  /// Get journeys by date range
  List<Journey> getJourneysByDateRange(DateTime start, DateTime end) {
    return _journeys.where((journey) {
      return journey.timestamp.isAfter(start) &&
          journey.timestamp.isBefore(end);
    }).toList();
  }

  /// Get journeys from today
  List<Journey> getTodayJourneys() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return getJourneysByDateRange(startOfDay, endOfDay);
  }

  /// Get journeys from this week
  List<Journey> getThisWeekJourneys() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfDay =
        DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    return getJourneysByDateRange(startOfDay, DateTime.now());
  }

  /// Get journeys from this month
  List<Journey> getThisMonthJourneys() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    return getJourneysByDateRange(startOfMonth, DateTime.now());
  }

  /// Search journeys by location (start or destination)
  List<Journey> searchJourneys(String query) {
    final lowerQuery = query.toLowerCase();
    return _journeys.where((journey) {
      return journey.startLocation.toLowerCase().contains(lowerQuery) ||
          journey.destination.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Get statistics for a specific time period
  Map<String, dynamic> getStatistics({DateTime? start, DateTime? end}) {
    List<Journey> filteredJourneys;

    if (start != null && end != null) {
      filteredJourneys = getJourneysByDateRange(start, end);
    } else {
      filteredJourneys = _journeys;
    }

    final totalJourneys = filteredJourneys.length;
    final totalDistance =
        filteredJourneys.fold(0.0, (sum, j) => sum + j.distance);
    final totalEnergy =
        filteredJourneys.fold(0.0, (sum, j) => sum + j.energyConsumed);
    final totalCarbon =
        filteredJourneys.fold(0.0, (sum, j) => sum + j.carbonSaved);
    final avgEfficiency = filteredJourneys.isEmpty
        ? 0.0
        : filteredJourneys.fold(0.0, (sum, j) => sum + j.vehicleEfficiency) /
            totalJourneys;

    return {
      'totalJourneys': totalJourneys,
      'totalDistance': totalDistance,
      'totalEnergy': totalEnergy,
      'totalCarbon': totalCarbon,
      'avgEfficiency': avgEfficiency,
      'treesEquivalent': totalCarbon / 21.77,
    };
  }

  /// Initialize with sample data (for testing)
  void initializeSampleData() {
    // Clear existing data
    _journeys.clear();

    // Add sample journeys
    final now = DateTime.now();

    _journeys.add(Journey(
      id: '1',
      startLocation: 'Marina Bay Sands',
      destination: 'Sentosa Island',
      vehicleEfficiency: 5.0,
      batteryLevel: 80.0,
      distance: 11.0,
      energyConsumed: 2.2,
      carbonSaved: 1.9,
      timestamp: now.subtract(const Duration(hours: 2)),
    ));

    _journeys.add(Journey(
      id: '2',
      startLocation: 'Orchard Road',
      destination: 'Changi Airport',
      vehicleEfficiency: 5.0,
      batteryLevel: 75.0,
      distance: 25.0,
      energyConsumed: 5.0,
      carbonSaved: 4.3,
      timestamp: now.subtract(const Duration(days: 1)),
    ));

    _journeys.add(Journey(
      id: '3',
      startLocation: 'Jurong East',
      destination: 'CBD',
      vehicleEfficiency: 5.0,
      batteryLevel: 90.0,
      distance: 18.0,
      energyConsumed: 3.6,
      carbonSaved: 3.1,
      timestamp: now.subtract(const Duration(days: 2)),
    ));

    notifyListeners();
  }

  /// Export journeys to JSON
  List<Map<String, dynamic>> exportToJson() {
    return _journeys.map((journey) => journey.toMap()).toList();
  }

  /// Import journeys from JSON
  void importFromJson(List<Map<String, dynamic>> jsonList) {
    _journeys.clear();
    for (var json in jsonList) {
      _journeys.add(Journey.fromMap(json));
    }
    // Sort by timestamp (newest first)
    _journeys.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    notifyListeners();
  }
}
