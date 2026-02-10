import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../service/journey_service.dart';

class SmartRoutePlanningPage extends StatefulWidget {
  const SmartRoutePlanningPage({super.key});

  @override
  State<SmartRoutePlanningPage> createState() => _SmartRoutePlanningPageState();
}

class _SmartRoutePlanningPageState extends State<SmartRoutePlanningPage> {
  final JourneyService _journeyService = JourneyService();

  // Location options
  final List<String> _locations = [
    'Marina Bay Sands',
    'Sentosa Island',
    'Orchard Road',
    'Changi Airport',
    'Jurong East',
    'CBD',
    'Universal Studios',
    'Gardens by the Bay',
    'Singapore Zoo',
    'Night Safari',
    'Botanic Gardens',
    'Clarke Quay',
    'Bugis',
    'Little India',
    'Chinatown',
    'East Coast Park',
    'Punggol',
    'Woodlands',
    'Tampines',
    'Bedok',
    'Ang Mo Kio',
    'Bishan',
    'Toa Payoh',
    'Queenstown',
    'Clementi',
  ];

  // Selected values
  String? _startLocation;
  String? _destination;
  double _vehicleEfficiency = 19.0; // km per kWh (default 60% of range 10-25)
  double _batteryLevel = 80.0; // percentage

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        title: const Text('Smart EV Route Planning'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // EV Icon
              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.electric_car,
                    size: 60,
                    color: Colors.green.shade700,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Start Location
              const Text(
                'Start Location',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    hint: const Text('Tap to select location'),
                    value: _startLocation,
                    items: _locations.map((location) {
                      return DropdownMenuItem(
                        value: location,
                        child: Text(location),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _startLocation = value;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Destination
              const Text(
                'Destination',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    hint: const Text('Tap to select location'),
                    value: _destination,
                    items: _locations.map((location) {
                      return DropdownMenuItem(
                        value: location,
                        child: Text(location),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _destination = value;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Vehicle Efficiency Slider
              Text(
                'Vehicle Efficiency: ${_vehicleEfficiency.toInt()} km per kWh',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: Colors.green.shade700,
                  inactiveTrackColor: Colors.grey.shade300,
                  thumbColor: Colors.green.shade700,
                  overlayColor: Colors.green.shade100,
                  trackHeight: 8,
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 14),
                ),
                child: Slider(
                  value: _vehicleEfficiency,
                  min: 10,
                  max: 25,
                  divisions: 15,
                  label: '${_vehicleEfficiency.toInt()} km/kWh',
                  onChanged: (value) {
                    setState(() {
                      _vehicleEfficiency = value;
                    });
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '10 km/kWh',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  Text(
                    '${((_vehicleEfficiency - 10) / 15 * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                  ),
                  Text(
                    '25 km/kWh',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Battery Level Slider
              const Text(
                'Battery Level (Optional)',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: Colors.green.shade700,
                  inactiveTrackColor: Colors.grey.shade300,
                  thumbColor: Colors.green.shade700,
                  overlayColor: Colors.green.shade100,
                  trackHeight: 8,
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 14),
                ),
                child: Slider(
                  value: _batteryLevel,
                  min: 0,
                  max: 100,
                  divisions: 20,
                  label: '${_batteryLevel.toInt()}%',
                  onChanged: (value) {
                    setState(() {
                      _batteryLevel = value;
                    });
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '0%',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  Text(
                    '${_batteryLevel.toInt()}%',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                  ),
                  Text(
                    '100%',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              // Plan Route Button (Opens Google Maps)
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _handlePlanRoute,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Plan Route',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Save Journey Button (Saves journey)
              SizedBox(
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: _handleSaveJourney,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.green.shade700,
                    side: BorderSide(color: Colors.green.shade700, width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.save),
                  label: const Text(
                    'Save Journey',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Info Box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.blue.shade700,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Save Your Journey',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Your saved journeys will appear in the Carbon Tracking page',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.blue.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Handle Plan Route button - Opens Google Maps
  void _handlePlanRoute() {
    // Validate inputs
    if (_startLocation == null || _destination == null) {
      _showErrorDialog('Please select both start location and destination');
      return;
    }

    if (_startLocation == _destination) {
      _showErrorDialog('Start location and destination cannot be the same');
      return;
    }

    // Show Google Maps URL dialog
    _showGoogleMapsDialog();
  }

  /// Handle Save Journey button - Saves journey and shows success dialog
  void _handleSaveJourney() {
    // Validate inputs
    if (_startLocation == null || _destination == null) {
      _showErrorDialog('Please select both start location and destination');
      return;
    }

    if (_startLocation == _destination) {
      _showErrorDialog('Start location and destination cannot be the same');
      return;
    }

    // Calculate distance
    final distance = _calculateDistance(_startLocation!, _destination!);

    // Save journey
    try {
      final journey = _journeyService.addJourney(
        startLocation: _startLocation!,
        destination: _destination!,
        vehicleEfficiency: _vehicleEfficiency,
        batteryLevel: _batteryLevel,
        distance: distance,
      );

      // Show success dialog
      _showSuccessDialog(journey);
    } catch (e) {
      _showErrorDialog('Failed to save journey: $e');
    }
  }

  /// Calculate distance between two locations
  double _calculateDistance(String start, String destination) {
    // Simplified distance matrix (in km)
    // In production, use Google Maps Distance Matrix API
    final Map<String, Map<String, double>> distances = {
      'Marina Bay Sands': {
        'Sentosa Island': 11.0,
        'Orchard Road': 5.0,
        'Changi Airport': 22.0,
        'Jurong East': 18.0,
        'CBD': 2.0,
        'Universal Studios': 12.0,
        'Gardens by the Bay': 1.5,
        'Singapore Zoo': 20.0,
        'Night Safari': 21.0,
        'Botanic Gardens': 7.0,
        'Clarke Quay': 2.5,
        'Bugis': 3.0,
        'Little India': 4.0,
        'Chinatown': 2.0,
        'East Coast Park': 10.0,
        'Punggol': 25.0,
        'Woodlands': 28.0,
        'Tampines': 20.0,
        'Bedok': 15.0,
        'Ang Mo Kio': 18.0,
        'Bishan': 14.0,
        'Toa Payoh': 10.0,
        'Queenstown': 8.0,
        'Clementi': 12.0,
      },
      'Punggol': {
        'Universal Studios': 27.0,
        'Marina Bay Sands': 25.0,
        'Sentosa Island': 30.0,
        'Orchard Road': 22.0,
        'Changi Airport': 18.0,
        'Jurong East': 35.0,
        'CBD': 23.0,
        'Gardens by the Bay': 24.0,
        'Singapore Zoo': 15.0,
        'Night Safari': 16.0,
        'Botanic Gardens': 20.0,
        'Clarke Quay': 23.0,
        'Bugis': 20.0,
        'Little India': 19.0,
        'Chinatown': 24.0,
        'East Coast Park': 15.0,
        'Woodlands': 12.0,
        'Tampines': 10.0,
        'Bedok': 12.0,
        'Ang Mo Kio': 10.0,
        'Bishan': 15.0,
        'Toa Payoh': 18.0,
        'Queenstown': 25.0,
        'Clementi': 28.0,
      },
      // Add more routes as needed
    };

    // Try to find distance in matrix
    if (distances.containsKey(start) &&
        distances[start]!.containsKey(destination)) {
      return distances[start]![destination]!;
    }

    // Try reverse direction
    if (distances.containsKey(destination) &&
        distances[destination]!.containsKey(start)) {
      return distances[destination]![start]!;
    }

    // Default distance if not found (fallback)
    return 15.0;
  }

  /// Show Google Maps URL dialog
  void _showGoogleMapsDialog() {
    final googleMapsUrl =
        'https://www.google.com/maps/dir/${Uri.encodeComponent(_startLocation!)}/${Uri.encodeComponent(_destination!)}';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: Row(
          children: [
            Icon(Icons.map, color: Colors.green.shade700),
            const SizedBox(width: 8),
            const Text('Open Google Maps'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Route Details:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.location_on,
                          color: Colors.green.shade700, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'From: $_startLocation',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.flag, color: Colors.red.shade700, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'To: $_destination',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              'Copy the Google Maps URL below:',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: SelectableText(
                googleMapsUrl,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.blue.shade700,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'ℹ️ Paste this URL in your browser to plan your route with different transport modes.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: googleMapsUrl));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.white),
                      SizedBox(width: 8),
                      Text('Google Maps URL copied to clipboard!'),
                    ],
                  ),
                  backgroundColor: Colors.green.shade700,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade700,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.copy),
            label: const Text('Copy URL'),
          ),
        ],
      ),
    );
  }

  /// Show success dialog after saving journey
  void _showSuccessDialog(dynamic journey) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green.shade700),
            const SizedBox(width: 8),
            const Text('Journey Saved!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your journey has been saved successfully!'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.route, color: Colors.green.shade700, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          journey.getRouteDisplay(),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Distance: ${journey.distance.toStringAsFixed(1)} km'),
                  Text(
                      'Energy: ${journey.energyConsumed.toStringAsFixed(1)} kWh'),
                  Text(
                      'Carbon Saved: ${journey.carbonSaved.toStringAsFixed(1)} kg CO₂'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'View your journey in the Carbon Tracking page.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/carbon-tracking');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade700,
              foregroundColor: Colors.white,
            ),
            child: const Text('View Carbon Page'),
          ),
        ],
      ),
    );
  }

  /// Show error dialog
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red.shade700),
            const SizedBox(width: 8),
            const Text('Error'),
          ],
        ),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
