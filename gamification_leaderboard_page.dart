import 'package:flutter/material.dart';
import '../service/journey_service.dart';

class GamificationLeaderboardPage extends StatefulWidget {
  const GamificationLeaderboardPage({super.key});

  @override
  State<GamificationLeaderboardPage> createState() =>
      _GamificationLeaderboardPageState();
}

class _GamificationLeaderboardPageState
    extends State<GamificationLeaderboardPage>
    with SingleTickerProviderStateMixin {
  final _journeyService = JourneyService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Mock leaderboard data
  final List<Map<String, dynamic>> _leaderboardData = [
    {'rank': 1, 'name': 'You', 'score': 0, 'isCurrentUser': true},
    {'rank': 2, 'name': 'Sandy Chng', 'score': 245, 'isCurrentUser': false},
    {
      'rank': 3,
      'name': 'Hong Ching Chong',
      'score': 198,
      'isCurrentUser': false
    },
    {'rank': 4, 'name': 'Valerie Hong', 'score': 176, 'isCurrentUser': false},
    {'rank': 5, 'name': 'Emma Tan', 'score': 154, 'isCurrentUser': false},
    {'rank': 6, 'name': 'David Lim', 'score': 132, 'isCurrentUser': false},
    {'rank': 7, 'name': 'Lisa Ng', 'score': 118, 'isCurrentUser': false},
    {'rank': 8, 'name': 'Tom Koh', 'score': 95, 'isCurrentUser': false},
  ];

  // Calculate user score based on journey stats
  int get _userScore {
    final journeys = _journeyService.totalJourneys;
    final carbon = _journeyService.totalCarbonSaved.toInt();
    final distance = _journeyService.totalDistance.toInt();

    // Score formula: journeys * 10 + carbon * 2 + distance / 10
    return (journeys * 10) + (carbon * 2) + (distance ~/ 10);
  }

  // Achievements list
  final List<Map<String, dynamic>> _achievements = [
    {
      'id': 'first_journey',
      'title': 'First Journey',
      'description': 'Complete your first EV journey',
      'icon': Icons.electric_car,
      'color': Colors.blue,
      'points': 10,
      'unlocked': false,
      'requirement': 1,
      'currentProgress': 0,
    },
    {
      'id': 'carbon_hero',
      'title': 'Carbon Hero',
      'description': 'Save 50kg of CO₂',
      'icon': Icons.eco,
      'color': Colors.green,
      'points': 50,
      'unlocked': false,
      'requirement': 50,
      'currentProgress': 0,
    },
    {
      'id': 'century_club',
      'title': 'Century Club',
      'description': 'Travel 100km in total',
      'icon': Icons.route,
      'color': Colors.orange,
      'points': 30,
      'unlocked': false,
      'requirement': 100,
      'currentProgress': 0,
    },
    {
      'id': 'energy_saver',
      'title': 'Energy Saver',
      'description': 'Save 10kWh of energy',
      'icon': Icons.battery_charging_full,
      'color': Colors.amber,
      'points': 40,
      'unlocked': false,
      'requirement': 10,
      'currentProgress': 0,
    },
    {
      'id': 'tree_planter',
      'title': 'Tree Planter',
      'description': 'Plant equivalent of 1 tree',
      'icon': Icons.park,
      'color': Colors.teal,
      'points': 25,
      'unlocked': false,
      'requirement': 1,
      'currentProgress': 0,
    },
    {
      'id': 'week_warrior',
      'title': 'Week Warrior',
      'description': 'Complete 7 journeys',
      'icon': Icons.calendar_today,
      'color': Colors.purple,
      'points': 35,
      'unlocked': false,
      'requirement': 7,
      'currentProgress': 0,
    },
  ];

  List<Map<String, dynamic>> get _updatedAchievements {
    final journeys = _journeyService.totalJourneys;
    final carbon = _journeyService.totalCarbonSaved;
    final distance = _journeyService.totalDistance;
    final energy = _journeyService.totalEnergy;
    final trees = _journeyService.treesEquivalent;

    return _achievements.map((achievement) {
      final id = achievement['id'];
      double progress = 0;
      bool unlocked = false;

      switch (id) {
        case 'first_journey':
          progress = journeys.toDouble();
          unlocked = journeys >= 1;
          break;
        case 'carbon_hero':
          progress = carbon;
          unlocked = carbon >= 50;
          break;
        case 'century_club':
          progress = distance;
          unlocked = distance >= 100;
          break;
        case 'energy_saver':
          progress = energy;
          unlocked = energy >= 10;
          break;
        case 'tree_planter':
          progress = trees;
          unlocked = trees >= 1;
          break;
        case 'week_warrior':
          progress = journeys.toDouble();
          unlocked = journeys >= 7;
          break;
      }

      return {
        ...achievement,
        'unlocked': unlocked,
        'currentProgress': progress,
      };
    }).toList();
  }

  int get _unlockedCount {
    return _updatedAchievements.where((a) => a['unlocked'] == true).length;
  }

  @override
  Widget build(BuildContext context) {
    // Update user score in leaderboard
    _leaderboardData[0]['score'] = _userScore;
    _leaderboardData.sort((a, b) => b['score'].compareTo(a['score']));

    // Update ranks
    for (int i = 0; i < _leaderboardData.length; i++) {
      _leaderboardData[i]['rank'] = i + 1;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFE5E5E5),
      appBar: AppBar(
        title: const Text('Achievements & Leaderboard'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Achievements'),
            Tab(text: 'Leaderboard'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAchievementsTab(),
          _buildLeaderboardTab(),
        ],
      ),
    );
  }

  Widget _buildAchievementsTab() {
    final achievements = _updatedAchievements;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purple.shade700, Colors.purple.shade500],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.purple.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  'Achievement Progress',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$_unlockedCount/${achievements.length}',
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Achievements Unlocked',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Achievements List
          const Text(
            'All Achievements',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),

          ...achievements
              .map((achievement) => _buildAchievementCard(achievement)),
        ],
      ),
    );
  }

  Widget _buildAchievementCard(Map<String, dynamic> achievement) {
    final unlocked = achievement['unlocked'] as bool;
    final progress = achievement['currentProgress'] as double;
    final requirement = achievement['requirement'] as int;
    final progressPercent = (progress / requirement).clamp(0.0, 1.0);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: unlocked ? 4 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: unlocked
              ? LinearGradient(
                  colors: [
                    achievement['color'].withOpacity(0.1),
                    achievement['color'].withOpacity(0.05),
                  ],
                )
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icon
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: unlocked ? achievement['color'] : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  achievement['icon'],
                  color: unlocked ? Colors.white : Colors.grey.shade500,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            achievement['title'],
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: unlocked
                                  ? Colors.black87
                                  : Colors.grey.shade600,
                            ),
                          ),
                        ),
                        if (unlocked)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.shade700,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'UNLOCKED',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      achievement['description'],
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Progress Bar
                    if (!unlocked) ...[
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: progressPercent,
                                backgroundColor: Colors.grey.shade200,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  achievement['color'],
                                ),
                                minHeight: 6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${progress.toInt()}/$requirement',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],

                    // Points
                    const SizedBox(height: 4),
                    Text(
                      '+${achievement['points']} points',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: achievement['color'],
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

  Widget _buildLeaderboardTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Your Rank Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.amber.shade700, Colors.amber.shade500],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.amber.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.emoji_events,
                  color: Colors.white,
                  size: 48,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Rank',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                      Text(
                        '#${_leaderboardData.firstWhere((e) => e['isCurrentUser'])['rank']}',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Score',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    Text(
                      '$_userScore',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Leaderboard Title
          const Text(
            'Global Leaderboard',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),

          // Leaderboard List
          ..._leaderboardData.map((user) => _buildLeaderboardCard(user)),
        ],
      ),
    );
  }

  Widget _buildLeaderboardCard(Map<String, dynamic> user) {
    final rank = user['rank'] as int;
    final isCurrentUser = user['isCurrentUser'] as bool;

    Color? rankColor;
    IconData? rankIcon;

    if (rank == 1) {
      rankColor = Colors.amber.shade700;
      rankIcon = Icons.emoji_events;
    } else if (rank == 2) {
      rankColor = Colors.grey.shade600;
      rankIcon = Icons.emoji_events;
    } else if (rank == 3) {
      rankColor = Colors.brown.shade600;
      rankIcon = Icons.emoji_events;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isCurrentUser ? 4 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isCurrentUser
            ? BorderSide(color: Colors.green.shade700, width: 2)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Rank
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: rankColor ?? Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: rankIcon != null
                    ? Icon(rankIcon, color: Colors.white, size: 24)
                    : Text(
                        '$rank',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: rankColor != null
                              ? Colors.white
                              : Colors.grey.shade700,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 16),

            // Name
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user['name'],
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isCurrentUser
                          ? Colors.green.shade700
                          : Colors.black87,
                    ),
                  ),
                  if (isCurrentUser)
                    Text(
                      'Keep going!',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                ],
              ),
            ),

            // Score
            Text(
              '${user['score']}',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isCurrentUser ? Colors.green.shade700 : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
