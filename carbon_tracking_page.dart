import 'package:flutter/material.dart';
import '../service/journey_service.dart';
import '../services/auth_service.dart';
import '../models/journey.dart';

class CarbonTrackingPage extends StatefulWidget {
  const CarbonTrackingPage({super.key});

  @override
  State<CarbonTrackingPage> createState() => _CarbonTrackingPageState();
}

class _CarbonTrackingPageState extends State<CarbonTrackingPage> {
  final _journeyService = JourneyService();
  final _authService = AuthService();
  int _selectedIndex = 2; // Carbon tab

  @override
  void initState() {
    super.initState();
    // Listen to journey service changes
    _journeyService.addListener(_onJourneyUpdate);
  }

  @override
  void dispose() {
    _journeyService.removeListener(_onJourneyUpdate);
    super.dispose();
  }

  void _onJourneyUpdate() {
    // Rebuild when journeys change
    if (mounted) {
      setState(() {});
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    // Check if user is in guest mode
    final isGuest = _authService.isGuestMode;

    if (isGuest) {
      // Guest mode: Only 3 tabs (Home, Journey, Carbon)
      switch (index) {
        case 0:
          Navigator.pushNamed(context, '/home');
          break;
        case 1:
          Navigator.pushNamed(context, '/smart-route');
          break;
        case 2:
          // Already on Carbon
          break;
      }
    } else {
      // Logged in mode: 4 tabs (Home, Journey, Carbon, Me)
      switch (index) {
        case 0:
          Navigator.pushNamed(context, '/home');
          break;
        case 1:
          Navigator.pushNamed(context, '/smart-route');
          break;
        case 2:
          // Already on Carbon
          break;
        case 3:
          Navigator.pushNamed(context, '/profile');
          break;
      }
    }
  }

  void _deleteJourney(String id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Journey'),
          content: const Text('Are you sure you want to delete this journey?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                _journeyService.deleteJourney(id);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Journey deleted'),
                    backgroundColor: Colors.green.shade700,
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
              ),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = _authService.isGuestMode;
    final journeys = _journeyService.journeys;
    final totalJourneys = _journeyService.totalJourneys;
    final totalDistance = _journeyService.totalDistance;
    final totalEnergy = _journeyService.totalEnergy;
    final totalCarbon = _journeyService.totalCarbonSaved;
    final treesEquivalent = _journeyService.treesEquivalent;

    return Scaffold(
      backgroundColor: const Color(0xFFE5E5E5),
      appBar: AppBar(
        title: const Text('Carbon Tracking'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        actions: [
          // ✅ NEW: Statistics Visualization Button
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () {
              Navigator.pushNamed(context, '/statistics-visualization');
            },
            tooltip: 'View Statistics',
          ),
          if (journeys.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: const Text('Clear All Journeys'),
                      content: const Text(
                          'Are you sure you want to delete all journeys?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            _journeyService.clearAllJourneys();
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('All journeys cleared'),
                                backgroundColor: Colors.green.shade700,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade700,
                          ),
                          child: const Text(
                            'Clear All',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
              tooltip: 'Clear all journeys',
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Guest mode notice
                if (isGuest)
                  Container(
                    padding: const EdgeInsets.all(15),
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue.shade700),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Guest Mode',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.shade700,
                                ),
                              ),
                              const Text(
                                'Login to save your journey data permanently',
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacementNamed(context, '/login');
                          },
                          child: const Text('Login'),
                        ),
                      ],
                    ),
                  ),

                // Carbon Statistics
                const Text(
                  'Carbon Savings Overview',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 20),

                // Total Carbon Saved Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.green.shade700, Colors.green.shade500],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Carbon Saved',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        journeys.isEmpty
                            ? '0 kg CO₂'
                            : '${totalCarbon.toStringAsFixed(1)} kg CO₂',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        journeys.isEmpty
                            ? 'Start saving journeys to track your impact'
                            : 'Equivalent to planting ${treesEquivalent.toStringAsFixed(1)} trees',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Statistics Grid
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Journeys',
                        journeys.isEmpty ? '0' : totalJourneys.toString(),
                        Icons.route,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Distance',
                        journeys.isEmpty
                            ? '0 km'
                            : '${totalDistance.toStringAsFixed(0)} km',
                        Icons.straighten,
                        Colors.orange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Energy',
                        journeys.isEmpty
                            ? '0 kWh'
                            : '${totalEnergy.toStringAsFixed(1)} kWh',
                        Icons.battery_charging_full,
                        Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Trees',
                        journeys.isEmpty
                            ? '0'
                            : treesEquivalent.toStringAsFixed(1),
                        Icons.park,
                        Colors.teal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 25),

                // ✅ NEW: View Detailed Statistics Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(context, '/statistics-visualization');
                    },
                    icon: const Icon(Icons.bar_chart),
                    label: const Text('View Detailed Statistics'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 25),

                // Journey History
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Journey History',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    if (journeys.isNotEmpty)
                      Text(
                        '${journeys.length} ${journeys.length == 1 ? 'journey' : 'journeys'}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 15),

                // Journey List
                if (journeys.isEmpty)
                  _buildEmptyState()
                else
                  Column(
                    children: journeys.map((journey) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildJourneyCard(journey),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.green.shade700,
        unselectedItemColor: Colors.grey.shade500,
        items: isGuest
            ? const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.route),
                  label: 'Journey',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.eco),
                  label: 'Carbon',
                ),
              ]
            : const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.route),
                  label: 'Journey',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.eco),
                  label: 'Carbon',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person),
                  label: 'Me',
                ),
              ],
      ),
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.eco_outlined,
              size: 64,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 15),
            Text(
              'No journeys yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start planning routes to track your carbon savings',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/smart-route');
              },
              icon: const Icon(Icons.add),
              label: const Text('Plan Your First Route'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJourneyCard(Journey journey) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.route,
                  color: Colors.green.shade700,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      journey.getRouteDisplay(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      journey.getTimeAgo(),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.delete_outline, color: Colors.red.shade400),
                onPressed: () => _deleteJourney(journey.id),
                tooltip: 'Delete journey',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildJourneyDetail(
                Icons.straighten,
                '${journey.distance.toStringAsFixed(1)} km',
              ),
              _buildJourneyDetail(
                Icons.battery_charging_full,
                '${journey.energyConsumed.toStringAsFixed(1)} kWh',
              ),
              _buildJourneyDetail(
                Icons.eco,
                '${journey.carbonSaved.toStringAsFixed(1)} kg CO₂',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildJourneyDetail(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade600),
        const SizedBox(width: 5),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}
