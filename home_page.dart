import 'package:flutter/material.dart';
import '../service/journey_service.dart';

// Global variables to track login status (simple solution)
class AppState {
  static bool isLoggedIn = false;
  static String userName = 'Guest';
  static String userEmail = ''; // ADDED: Email field for user email
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final JourneyService _journeyService = JourneyService();

  @override
  void initState() {
    super.initState();
    _journeyService.addListener(_updateUI);
  }

  @override
  void dispose() {
    _journeyService.removeListener(_updateUI);
    super.dispose();
  }

  void _updateUI() {
    setState(() {});
  }

  // Check if user is guest
  bool get _isGuest => !AppState.isLoggedIn;

  // Show login required dialog for guest users
  void _showLoginRequiredDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.lock, color: Colors.orange),
            SizedBox(width: 12),
            Text('Login Required'),
          ],
        ),
        content: const Text(
          'Please login to access this feature and save your data',
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/login').then((_) {
                setState(() {}); // Refresh UI after login
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Login'),
          ),
        ],
      ),
    );
  }

  // Handle navigation with guest mode check
  void _handleNavigation(String route, {bool allowGuest = false}) {
    if (_isGuest && !allowGuest) {
      _showLoginRequiredDialog();
    } else {
      Navigator.pushNamed(context, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF4CAF50), Color(0xFF45A049)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.bolt, color: Colors.white, size: 32),
                            SizedBox(width: 8),
                            Text(
                              'EcoVolt',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.bar_chart,
                                  color: Colors.white),
                              onPressed: () => _handleNavigation(
                                  '/statistics-visualization',
                                  allowGuest: false),
                            ),
                            if (_isGuest)
                              ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.pushNamed(context, '/login')
                                      .then((_) {
                                    setState(() {}); // Refresh UI after login
                                  });
                                },
                                icon: const Icon(Icons.login, size: 18),
                                label: const Text('Login'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.green,
                                ),
                              )
                            else
                              IconButton(
                                icon: const Icon(Icons.person,
                                    color: Colors.white),
                                onPressed: () =>
                                    Navigator.pushNamed(context, '/profile'),
                              ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _isGuest
                          ? 'Welcome, Guest!'
                          : 'Welcome, ${AppState.userName}!',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _isGuest
                          ? 'Try our route planner! Login to save your journeys'
                          : 'Track your eco-friendly journey',
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Your Impact Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Impact',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.route,
                            title: 'Total Journeys',
                            value: _isGuest
                                ? '0'
                                : '${_journeyService.totalJourneys}',
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.eco,
                            title: 'Carbon Saved',
                            value: _isGuest
                                ? '0 kg'
                                : '${_journeyService.totalCarbonSaved.toStringAsFixed(1)} kg',
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.battery_charging_full,
                            title: 'Energy Saved',
                            value: _isGuest
                                ? '0 kWh'
                                : '${_journeyService.totalEnergy.toStringAsFixed(1)} kWh',
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.park,
                            title: 'Trees Planted',
                            value: _isGuest
                                ? '0'
                                : '${_journeyService.treesEquivalent.toStringAsFixed(0)}',
                            color: Colors.teal,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Quick Actions
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Quick Actions',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildActionButton(
                      icon: Icons.map,
                      title: 'Plan New Route',
                      subtitle:
                          'Find the most efficient route for your journey',
                      color: Colors.green,
                      badge: _isGuest ? 'Try Now' : null,
                      onTap: () =>
                          _handleNavigation('/smart-route', allowGuest: true),
                    ),
                    const SizedBox(height: 12),
                    _buildActionButton(
                      icon: Icons.bar_chart,
                      title: 'Track Carbon',
                      subtitle: 'View your environmental impact',
                      color: Colors.blue,
                      badge: _isGuest ? 'Login Required' : null,
                      onTap: () => _handleNavigation('/carbon-tracking',
                          allowGuest: false),
                    ),
                    const SizedBox(height: 12),
                    _buildActionButton(
                      icon: Icons.lightbulb,
                      title: 'Eco Tips',
                      subtitle: 'Get recommendations for efficient driving',
                      color: Colors.amber,
                      badge: _isGuest ? 'Try Now' : null,
                      onTap: () => _handleNavigation('/eco-recommendations',
                          allowGuest: true),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Additional Features (Bonus Features)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Additional Features',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (_isGuest)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.orange),
                            ),
                            child: const Text(
                              'Login to Unlock',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildActionButton(
                      icon: Icons.ev_station,
                      title: 'Charging Station Finder',
                      subtitle: 'Find nearby EV charging stations',
                      color: Colors.blue,
                      badge: _isGuest ? '🔒' : null,
                      onTap: () => _handleNavigation('/charging-stations',
                          allowGuest: false),
                    ),
                    const SizedBox(height: 12),
                    _buildActionButton(
                      icon: Icons.wb_cloudy,
                      title: 'Weather Range Prediction',
                      subtitle: 'Calculate range based on weather conditions',
                      color: Colors.cyan,
                      badge: _isGuest ? '🔒' : null,
                      onTap: () => _handleNavigation('/weather-range',
                          allowGuest: false),
                    ),
                    const SizedBox(height: 12),
                    _buildActionButton(
                      icon: Icons.emoji_events,
                      title: 'Achievements & Leaderboard',
                      subtitle: 'Unlock achievements and compete with others',
                      color: Colors.amber,
                      badge: _isGuest ? '🔒' : null,
                      onTap: () =>
                          _handleNavigation('/gamification', allowGuest: false),
                    ),
                    const SizedBox(height: 12),
                    _buildActionButton(
                      icon: Icons.schedule,
                      title: 'Smart Charging Scheduler',
                      subtitle: 'Schedule charging to save money',
                      color: Colors.purple,
                      badge: _isGuest ? '🔒' : null,
                      onTap: () => _handleNavigation('/smart-charging',
                          allowGuest: false),
                    ),
                    const SizedBox(height: 12),
                    _buildActionButton(
                      icon: Icons.psychology,
                      title: 'AI Driving Coach',
                      subtitle: 'Get real-time driving feedback',
                      color: Colors.deepOrange,
                      badge: _isGuest ? '🔒' : null,
                      onTap: () =>
                          _handleNavigation('/ai-coach', allowGuest: false),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Features Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Features',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildFeatureCard(
                            icon: Icons.route,
                            title: 'Route Planning',
                            color: Colors.green,
                            badge: _isGuest ? '✓' : null,
                            onTap: () => _handleNavigation('/smart-route',
                                allowGuest: true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildFeatureCard(
                            icon: Icons.eco,
                            title: 'Carbon Tracking',
                            color: Colors.teal,
                            badge: _isGuest ? '🔒' : null,
                            onTap: () => _handleNavigation('/carbon-tracking',
                                allowGuest: false),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildFeatureCard(
                            icon: Icons.lightbulb,
                            title: 'Eco Tips',
                            color: Colors.amber,
                            badge: _isGuest ? '✓' : null,
                            onTap: () => _handleNavigation(
                                '/eco-recommendations',
                                allowGuest: true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildFeatureCard(
                            icon: Icons.info,
                            title: 'About',
                            color: Colors.blue,
                            badge: _isGuest ? '✓' : null,
                            onTap: () => Navigator.pushNamed(context, '/about'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: _isGuest
            ? const [
                // Guest mode: Only 3 tabs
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
                // Logged-in mode: All 4 tabs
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
        onTap: (index) {
          if (index == 0) {
            // Already on home
          } else if (index == 1) {
            _handleNavigation('/smart-route', allowGuest: true);
          } else if (index == 2) {
            _handleNavigation('/carbon-tracking', allowGuest: false);
          } else if (index == 3 && !_isGuest) {
            // Only navigate to profile if logged in
            _handleNavigation('/profile', allowGuest: false);
          }
        },
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
    String? badge,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (badge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: badge == 'Try Now'
                                ? Colors.green.withOpacity(0.2)
                                : badge == 'Login Required'
                                    ? Colors.orange.withOpacity(0.2)
                                    : Colors.grey.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            badge,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: badge == 'Try Now'
                                  ? Colors.green
                                  : badge == 'Login Required'
                                      ? Colors.orange
                                      : Colors.grey,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
    String? badge,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 32),
                ),
                if (badge != null)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: badge == '✓' ? Colors.green : Colors.orange,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        badge,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
