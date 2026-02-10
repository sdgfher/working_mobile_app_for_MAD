import 'package:flutter/material.dart';
import 'dart:math' as math;

class WeatherRangePredictionPage extends StatefulWidget {
  const WeatherRangePredictionPage({super.key});

  @override
  State<WeatherRangePredictionPage> createState() =>
      _WeatherRangePredictionPageState();
}

class _WeatherRangePredictionPageState
    extends State<WeatherRangePredictionPage> {
  double _vehicleEfficiency = 19.0;
  double _batteryLevel = 80.0;
  String? _startLocation;
  String? _destination;
  bool _showResults = false;

  // Weather conditions (simulated - in real app, fetch from API)
  final Map<String, dynamic> _currentWeather = {
    'condition': 'Sunny', // Can be: Sunny, Rainy, Cloudy
    'temperature': 28.0,
    'humidity': 75.0,
    'windSpeed': 12.0,
  };

  // Singapore locations
  final List<String> _locations = [
    'Marina Bay',
    'Orchard Road',
    'Changi Airport',
    'Jurong East',
    'Woodlands',
    'Tampines',
    'Clementi',
    'Ang Mo Kio',
    'Bedok',
    'Yishun',
    'Bukit Timah',
    'Sentosa',
    'Punggol',
    'Sengkang',
    'Bishan',
    'Toa Payoh',
    'Queenstown',
    'Serangoon',
    'Hougang',
    'Pasir Ris',
  ];

  // Simulate different weather conditions
  void _changeWeatherCondition() {
    setState(() {
      final conditions = ['Sunny', 'Rainy', 'Cloudy'];
      final random = math.Random();
      final newCondition = conditions[random.nextInt(conditions.length)];

      _currentWeather['condition'] = newCondition;

      // Adjust temperature and humidity based on condition
      switch (newCondition) {
        case 'Sunny':
          _currentWeather['temperature'] =
              28.0 + random.nextDouble() * 4; // 28-32°C
          _currentWeather['humidity'] =
              65.0 + random.nextDouble() * 15; // 65-80%
          _currentWeather['windSpeed'] =
              8.0 + random.nextDouble() * 8; // 8-16 km/h
          break;
        case 'Rainy':
          _currentWeather['temperature'] =
              24.0 + random.nextDouble() * 3; // 24-27°C
          _currentWeather['humidity'] =
              85.0 + random.nextDouble() * 10; // 85-95%
          _currentWeather['windSpeed'] =
              15.0 + random.nextDouble() * 15; // 15-30 km/h
          break;
        case 'Cloudy':
          _currentWeather['temperature'] =
              26.0 + random.nextDouble() * 3; // 26-29°C
          _currentWeather['humidity'] =
              75.0 + random.nextDouble() * 10; // 75-85%
          _currentWeather['windSpeed'] =
              10.0 + random.nextDouble() * 10; // 10-20 km/h
          break;
      }
    });
  }

  @override
  void initState() {
    super.initState();
    // Simulate weather change every time page is opened
    _changeWeatherCondition();
  }

  /// Calculate weather impact on vehicle efficiency
  double _getWeatherImpactFactor() {
    final condition = _currentWeather['condition'] as String;
    final temperature = _currentWeather['temperature'] as double;
    final windSpeed = _currentWeather['windSpeed'] as double;

    double impactFactor = 1.0;

    // Weather condition impact
    switch (condition) {
      case 'Sunny':
        impactFactor *= 1.0; // No impact
        break;
      case 'Rainy':
        impactFactor *= 0.85; // 15% reduction due to wet roads, AC usage
        break;
      case 'Cloudy':
        impactFactor *= 0.95; // 5% reduction due to occasional rain
        break;
    }

    // Temperature impact (optimal range: 20-25°C)
    if (temperature < 20) {
      // Cold weather reduces efficiency
      impactFactor *= (0.7 + (temperature / 100)); // Up to 30% reduction
    } else if (temperature > 30) {
      // Hot weather reduces efficiency (AC usage)
      impactFactor *=
          (1.0 - ((temperature - 30) * 0.02)); // 2% per degree above 30°C
    }

    // Wind impact (high wind reduces efficiency)
    if (windSpeed > 20) {
      impactFactor *= (1.0 - ((windSpeed - 20) * 0.01)); // 1% per km/h above 20
    }

    return impactFactor;
  }

  /// Calculate distance between two locations (mock)
  double _calculateDistance() {
    if (_startLocation == null || _destination == null) return 0;
    if (_startLocation == _destination) return 0;

    // Mock distance calculation (in real app, use Google Maps Distance Matrix API)
    final random = math.Random(_startLocation.hashCode + _destination.hashCode);
    return 10.0 + random.nextDouble() * 40.0; // 10-50 km
  }

  /// Calculate weather-adjusted range
  Map<String, dynamic> _calculateWeatherAdjustedRange() {
    const batteryCapacity = 75.0; // 75 kWh battery
    final usableBattery = batteryCapacity * (_batteryLevel / 100);

    // Base range calculation
    final baseRange = _vehicleEfficiency * usableBattery;

    // Apply weather impact
    final weatherImpact = _getWeatherImpactFactor();
    final adjustedRange = baseRange * weatherImpact;

    // Calculate distance needed
    final distance = _calculateDistance();

    // Determine if journey is possible
    final isPossible = adjustedRange >= distance;
    final remainingRange = adjustedRange - distance;

    return {
      'baseRange': baseRange,
      'adjustedRange': adjustedRange,
      'weatherImpact': weatherImpact,
      'distance': distance,
      'isPossible': isPossible,
      'remainingRange': remainingRange,
      'impactPercentage': ((1 - weatherImpact) * 100),
    };
  }

  void _calculateRange() {
    if (_startLocation == null || _destination == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select both start location and destination'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _showResults = true;
    });
  }

  IconData _getWeatherIcon() {
    switch (_currentWeather['condition']) {
      case 'Sunny':
        return Icons.wb_sunny;
      case 'Rainy':
        return Icons.umbrella;
      case 'Cloudy':
        return Icons.wb_cloudy;
      default:
        return Icons.wb_sunny;
    }
  }

  Color _getWeatherColor() {
    switch (_currentWeather['condition']) {
      case 'Sunny':
        return Colors.orange;
      case 'Rainy':
        return Colors.blue;
      case 'Cloudy':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final results = _showResults ? _calculateWeatherAdjustedRange() : null;

    return Scaffold(
      backgroundColor: const Color(0xFFE5E5E5),
      appBar: AppBar(
        title: const Text(
          'Weather-Based Range',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.green.shade700,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _changeWeatherCondition();
              setState(() {
                _showResults = false;
              });
            },
            tooltip: 'Refresh Weather',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Weather Card
            Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _getWeatherColor(),
                    _getWeatherColor().withOpacity(0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Icon(
                    _getWeatherIcon(),
                    size: 64,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${_currentWeather['temperature'].toStringAsFixed(0)}°C',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    _currentWeather['condition'],
                    style: const TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Icon(Icons.water_drop,
                              color: Colors.white, size: 28),
                          const SizedBox(height: 4),
                          Text(
                            '${_currentWeather['humidity'].toStringAsFixed(0)}%',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const Text(
                            'Humidity',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Icon(Icons.air, color: Colors.white, size: 28),
                          const SizedBox(height: 4),
                          Text(
                            '${_currentWeather['windSpeed'].toStringAsFixed(0)} km/h',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const Text(
                            'Wind Speed',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Start Location
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Start Location',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _startLocation,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    hint: const Text('Select start location'),
                    items: _locations.map((location) {
                      return DropdownMenuItem(
                        value: location,
                        child: Text(location),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _startLocation = value;
                        _showResults = false;
                      });
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Destination
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Destination',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _destination,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: Colors.green, width: 2),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: Colors.green, width: 2),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: Colors.green, width: 2),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    hint: const Text('Select destination'),
                    items: _locations.map((location) {
                      return DropdownMenuItem(
                        value: location,
                        child: Text(location),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _destination = value;
                        _showResults = false;
                      });
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Vehicle Efficiency
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vehicle Efficiency: ${_vehicleEfficiency.toStringAsFixed(0)} km per kWh',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Slider(
                    value: _vehicleEfficiency,
                    min: 10,
                    max: 25,
                    divisions: 15,
                    activeColor: Colors.green,
                    label: _vehicleEfficiency.toStringAsFixed(0),
                    onChanged: (value) {
                      setState(() {
                        _vehicleEfficiency = value;
                        _showResults = false;
                      });
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('10 km/kWh'),
                      Text(
                        '${((_vehicleEfficiency - 10) / 15 * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const Text('25 km/kWh'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Battery Level
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Battery Level (Optional)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Slider(
                    value: _batteryLevel,
                    min: 0,
                    max: 100,
                    divisions: 20,
                    activeColor: Colors.green,
                    label: '${_batteryLevel.toStringAsFixed(0)}%',
                    onChanged: (value) {
                      setState(() {
                        _batteryLevel = value;
                        _showResults = false;
                      });
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('0%'),
                      Text(
                        '${_batteryLevel.toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const Text('100%'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Calculate Button
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _calculateRange,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Calculate Weather-Adjusted Range',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Results
            if (_showResults && results != null) ...[
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      results['isPossible'] ? Colors.green : Colors.red,
                      results['isPossible']
                          ? Colors.green.shade300
                          : Colors.red.shade300,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Icon(
                      results['isPossible']
                          ? Icons.check_circle
                          : Icons.warning,
                      size: 64,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      results['isPossible']
                          ? 'Journey Possible!'
                          : 'Insufficient Range',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildResultRow(
                      'Base Range',
                      '${results['baseRange'].toStringAsFixed(1)} km',
                    ),
                    const SizedBox(height: 12),
                    _buildResultRow(
                      'Weather-Adjusted Range',
                      '${results['adjustedRange'].toStringAsFixed(1)} km',
                    ),
                    const SizedBox(height: 12),
                    _buildResultRow(
                      'Weather Impact',
                      '-${results['impactPercentage'].toStringAsFixed(1)}%',
                    ),
                    const SizedBox(height: 12),
                    _buildResultRow(
                      'Distance to Destination',
                      '${results['distance'].toStringAsFixed(1)} km',
                    ),
                    const SizedBox(height: 12),
                    _buildResultRow(
                      'Remaining Range',
                      '${results['remainingRange'].toStringAsFixed(1)} km',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.white,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
