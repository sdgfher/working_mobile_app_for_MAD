import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math' as math;

class AIDrivingCoachPage extends StatefulWidget {
  const AIDrivingCoachPage({super.key});

  @override
  State<AIDrivingCoachPage> createState() => _AIDrivingCoachPageState();
}

class _AIDrivingCoachPageState extends State<AIDrivingCoachPage> {
  bool _isMonitoring = false;
  int _drivingScore = 0;
  Timer? _monitoringTimer;

  // Driving metrics
  int _smoothAccelerations = 0;
  int _harshBrakings = 0;
  int _rapidAccelerations = 0;
  int _sharpTurns = 0;
  double _averageSpeed = 0;
  int _duration = 0; // seconds

  // Real-time feedback
  String _currentFeedback = 'Start monitoring to receive feedback';
  Color _feedbackColor = Colors.grey;

  // Mock driving events for simulation
  final List<String> _positiveEvents = [
    'Smooth acceleration detected! +5 points',
    'Maintaining optimal speed! +3 points',
    'Gentle braking! +4 points',
    'Efficient driving! +5 points',
  ];

  final List<String> _negativeEvents = [
    'Harsh braking detected! -3 points',
    'Rapid acceleration! -4 points',
    'Sharp turn detected! -2 points',
    'Speed fluctuation! -2 points',
  ];

  void _startMonitoring() {
    setState(() {
      _isMonitoring = true;
      _drivingScore = 100;
      _smoothAccelerations = 0;
      _harshBrakings = 0;
      _rapidAccelerations = 0;
      _sharpTurns = 0;
      _duration = 0;
      _currentFeedback = 'Monitoring started... Drive safely!';
      _feedbackColor = Colors.blue;
    });

    // Simulate driving events every 3-5 seconds
    _monitoringTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!_isMonitoring) {
        timer.cancel();
        return;
      }

      _simulateDrivingEvent();
      setState(() {
        _duration += 3;
        _averageSpeed = 45 + math.Random().nextDouble() * 20; // 45-65 km/h
      });
    });
  }

  void _simulateDrivingEvent() {
    final random = math.Random();
    final isPositive = random.nextBool();

    if (isPositive) {
      // Positive event
      final event = _positiveEvents[random.nextInt(_positiveEvents.length)];
      setState(() {
        _smoothAccelerations++;
        _drivingScore = (_drivingScore + 5).clamp(0, 100);
        _currentFeedback = event;
        _feedbackColor = Colors.green;
      });
    } else {
      // Negative event
      final event = _negativeEvents[random.nextInt(_negativeEvents.length)];
      final eventType = random.nextInt(3);

      setState(() {
        if (eventType == 0) {
          _harshBrakings++;
          _drivingScore = (_drivingScore - 3).clamp(0, 100);
        } else if (eventType == 1) {
          _rapidAccelerations++;
          _drivingScore = (_drivingScore - 4).clamp(0, 100);
        } else {
          _sharpTurns++;
          _drivingScore = (_drivingScore - 2).clamp(0, 100);
        }
        _currentFeedback = event;
        _feedbackColor = Colors.orange;
      });
    }
  }

  void _stopMonitoring() {
    _monitoringTimer?.cancel();
    setState(() {
      _isMonitoring = false;
    });

    // Show trip summary
    _showTripSummary();
  }

  void _showTripSummary() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Trip Summary'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _getScoreColor(_drivingScore).withOpacity(0.1),
                        border: Border.all(
                          color: _getScoreColor(_drivingScore),
                          width: 8,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '$_drivingScore',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: _getScoreColor(_drivingScore),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _getScoreLabel(_drivingScore),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _getScoreColor(_drivingScore),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildSummaryRow(
                  'Duration', '${(_duration ~/ 60)} min ${_duration % 60} sec'),
              _buildSummaryRow(
                  'Average Speed', '${_averageSpeed.toStringAsFixed(1)} km/h'),
              const Divider(),
              _buildSummaryRow('Smooth Accelerations', '$_smoothAccelerations',
                  Colors.green),
              _buildSummaryRow('Harsh Brakings', '$_harshBrakings', Colors.red),
              _buildSummaryRow(
                  'Rapid Accelerations', '$_rapidAccelerations', Colors.orange),
              _buildSummaryRow('Sharp Turns', '$_sharpTurns', Colors.orange),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb,
                            color: Colors.blue.shade700, size: 20),
                        const SizedBox(width: 8),
                        const Text(
                          'Tips for Improvement',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ..._getTipsForImprovement(),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _startMonitoring();
            },
            child: const Text('Start New Trip'),
          ),
        ],
      ),
    );
  }

  List<Widget> _getTipsForImprovement() {
    List<Widget> tips = [];

    if (_harshBrakings > 2) {
      tips.add(_buildTipText('• Anticipate stops and brake gradually'));
    }
    if (_rapidAccelerations > 2) {
      tips.add(_buildTipText('• Accelerate smoothly to save energy'));
    }
    if (_sharpTurns > 2) {
      tips.add(_buildTipText('• Take turns more gently'));
    }
    if (tips.isEmpty) {
      tips.add(_buildTipText('• Great driving! Keep it up!'));
    }

    return tips;
  }

  Widget _buildTipText(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, [Color? valueColor]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: valueColor ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  String _getScoreLabel(int score) {
    if (score >= 90) return 'Excellent';
    if (score >= 80) return 'Good';
    if (score >= 70) return 'Fair';
    if (score >= 60) return 'Needs Improvement';
    return 'Poor';
  }

  @override
  void dispose() {
    _monitoringTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE5E5E5),
      appBar: AppBar(
        title: const Text('AI Driving Coach'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Driving Score Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _isMonitoring
                      ? [Colors.green.shade700, Colors.green.shade500]
                      : [Colors.grey.shade600, Colors.grey.shade400],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: (_isMonitoring ? Colors.green : Colors.grey)
                        .withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    'Driving Score',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '$_drivingScore',
                    style: const TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    _isMonitoring ? 'Monitoring...' : 'Not Monitoring',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Real-time Feedback Card
            if (_isMonitoring)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _feedbackColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _feedbackColor, width: 2),
                ),
                child: Row(
                  children: [
                    Icon(
                        _feedbackColor == Colors.green
                            ? Icons.check_circle
                            : Icons.info,
                        color: _feedbackColor,
                        size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _currentFeedback,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _feedbackColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (_isMonitoring) const SizedBox(height: 24),

            // Metrics Grid
            if (_isMonitoring) ...[
              const Text(
                'Trip Metrics',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      'Duration',
                      '${(_duration ~/ 60)}:${(_duration % 60).toString().padLeft(2, '0')}',
                      Icons.timer,
                      Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMetricCard(
                      'Avg Speed',
                      '${_averageSpeed.toStringAsFixed(0)} km/h',
                      Icons.speed,
                      Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      'Smooth',
                      '$_smoothAccelerations',
                      Icons.check_circle,
                      Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMetricCard(
                      'Harsh Events',
                      '${_harshBrakings + _rapidAccelerations + _sharpTurns}',
                      Icons.warning,
                      Colors.red,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],

            // Control Button
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _isMonitoring ? _stopMonitoring : _startMonitoring,
                icon: Icon(
                  _isMonitoring ? Icons.stop : Icons.play_arrow,
                  size: 28,
                ),
                label: Text(
                  _isMonitoring ? 'Stop Monitoring' : 'Start Monitoring',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isMonitoring
                      ? Colors.red.shade600
                      : Colors.green.shade700,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Info Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline,
                          color: Colors.blue.shade700, size: 24),
                      const SizedBox(width: 12),
                      const Text(
                        'How It Works',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildInfoRow(Icons.sensors,
                      'Uses phone sensors to detect driving patterns'),
                  _buildInfoRow(Icons.notifications_active,
                      'Provides real-time voice feedback'),
                  _buildInfoRow(
                      Icons.analytics, 'Analyzes your driving efficiency'),
                  _buildInfoRow(Icons.tips_and_updates,
                      'Suggests personalized improvements'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
