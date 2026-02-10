import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../service/journey_service.dart';
import '../models/journey.dart';

class StatisticsVisualizationPage extends StatefulWidget {
  const StatisticsVisualizationPage({super.key});

  @override
  State<StatisticsVisualizationPage> createState() =>
      _StatisticsVisualizationPageState();
}

class _StatisticsVisualizationPageState
    extends State<StatisticsVisualizationPage> {
  final _journeyService = JourneyService();

  @override
  void initState() {
    super.initState();
    _journeyService.addListener(_onDataUpdate);
  }

  @override
  void dispose() {
    _journeyService.removeListener(_onDataUpdate);
    super.dispose();
  }

  void _onDataUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasData = _journeyService.totalJourneys > 0;

    return Scaffold(
      backgroundColor: const Color(0xFFE5E5E5),
      appBar: AppBar(
        title: const Text(
          'Statistics Visualization',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: hasData
          ? SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Overview Card
                  _buildOverviewCard(),
                  const SizedBox(height: 20),

                  // Bar Chart
                  _buildSectionTitle('Statistics Comparison'),
                  const SizedBox(height: 10),
                  _buildBarChart(),
                  const SizedBox(height: 30),

                  // Pie Chart
                  _buildSectionTitle('Carbon Distribution'),
                  const SizedBox(height: 10),
                  _buildPieChart(),
                  const SizedBox(height: 30),

                  // Progress Indicators
                  _buildSectionTitle('Progress Metrics'),
                  const SizedBox(height: 10),
                  _buildProgressIndicators(),
                  const SizedBox(height: 30),

                  // Journey List
                  _buildSectionTitle('Journey Breakdown'),
                  const SizedBox(height: 10),
                  _buildJourneyList(),
                ],
              ),
            )
          : _buildEmptyState(),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildOverviewCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade700, Colors.green.shade500],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'Total Environmental Impact',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${_journeyService.totalCarbonSaved.toStringAsFixed(1)} kg CO₂',
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Saved from ${_journeyService.totalJourneys} journeys',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart() {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(20),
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
      child: CustomPaint(
        painter: BarChartPainter(
          journeys: _journeyService.totalJourneys.toDouble(),
          carbon: _journeyService.totalCarbonSaved,
          energy: _journeyService.totalEnergy,
          trees: _journeyService.treesEquivalent,
        ),
        child: Container(),
      ),
    );
  }

  Widget _buildPieChart() {
    final journeys = _journeyService.journeys;
    if (journeys.isEmpty) {
      return const SizedBox();
    }

    return Container(
      height: 300,
      padding: const EdgeInsets.all(20),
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
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: CustomPaint(
              painter: PieChartPainter(
                journeys: journeys,
              ),
              child: Container(),
            ),
          ),
          Expanded(
            flex: 2,
            child: _buildPieChartLegend(),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChartLegend() {
    final journeys = _journeyService.journeys;
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
    ];

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(
        math.min(journeys.length, 6),
        (index) {
          final journey = journeys[index];
          final color = colors[index % colors.length];
          final percentage =
              (journey.carbonSaved / _journeyService.totalCarbonSaved * 100)
                  .toStringAsFixed(1);

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        journey.getRouteDisplay(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '$percentage%',
                        style: TextStyle(
                          fontSize: 9,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProgressIndicators() {
    return Container(
      padding: const EdgeInsets.all(20),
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
          _buildProgressBar(
            'Carbon Saved',
            _journeyService.totalCarbonSaved,
            20.0, // Goal: 20 kg
            Colors.green,
            'kg CO₂',
          ),
          const SizedBox(height: 20),
          _buildProgressBar(
            'Energy Saved',
            _journeyService.totalEnergy,
            10.0, // Goal: 10 kWh
            Colors.orange,
            'kWh',
          ),
          const SizedBox(height: 20),
          _buildProgressBar(
            'Distance Traveled',
            _journeyService.totalDistance,
            100.0, // Goal: 100 km
            Colors.blue,
            'km',
          ),
          const SizedBox(height: 20),
          _buildProgressBar(
            'Trees Equivalent',
            _journeyService.treesEquivalent,
            1.0, // Goal: 1 tree
            Colors.teal,
            'trees',
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(
    String label,
    double value,
    double goal,
    Color color,
    String unit,
  ) {
    final progress = (value / goal).clamp(0.0, 1.0);
    final percentage = (progress * 100).toStringAsFixed(0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            Text(
              '${value.toStringAsFixed(1)} / ${goal.toStringAsFixed(0)} $unit',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Stack(
          children: [
            Container(
              height: 10,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            FractionallySizedBox(
              widthFactor: progress,
              child: Container(
                height: 10,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '$percentage% of goal',
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildJourneyList() {
    final journeys = _journeyService.journeys;

    return Container(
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
        children: List.generate(
          journeys.length,
          (index) {
            final journey = journeys[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.green.shade100,
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                journey.getRouteDisplay(),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                '${journey.distance.toStringAsFixed(1)} km • ${journey.carbonSaved.toStringAsFixed(1)} kg CO₂',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              trailing: Text(
                journey.getTimeAgo(),
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade500,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bar_chart,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 20),
          Text(
            'No Data Yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Start adding journeys to see statistics',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, '/smart-route');
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Journey'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade700,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 30,
                vertical: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// Custom Painters
// ============================================================================

class BarChartPainter extends CustomPainter {
  final double journeys;
  final double carbon;
  final double energy;
  final double trees;

  BarChartPainter({
    required this.journeys,
    required this.carbon,
    required this.energy,
    required this.trees,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Normalize values to fit in chart
    final maxValue = [journeys, carbon, energy, trees * 10].reduce(math.max);
    if (maxValue == 0) return;

    final barWidth = size.width / 5;
    final chartHeight = size.height - 60;

    // Draw bars
    final bars = [
      {'value': journeys, 'color': Colors.blue, 'label': 'Journeys'},
      {'value': carbon, 'color': Colors.green, 'label': 'Carbon (kg)'},
      {'value': energy, 'color': Colors.orange, 'label': 'Energy (kWh)'},
      {'value': trees * 10, 'color': Colors.teal, 'label': 'Trees (×10)'},
    ];

    for (int i = 0; i < bars.length; i++) {
      final bar = bars[i];
      final value = bar['value'] as double;
      final color = bar['color'] as Color;
      final label = bar['label'] as String;

      final barHeight = (value / maxValue) * chartHeight;
      final x = (i + 0.5) * barWidth;
      final y = chartHeight - barHeight;

      // Draw bar
      paint.color = color;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, barWidth * 0.6, barHeight),
          const Radius.circular(8),
        ),
        paint,
      );

      // Draw value
      final textPainter = TextPainter(
        text: TextSpan(
          text: value.toStringAsFixed(1),
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x + (barWidth * 0.6 - textPainter.width) / 2, y - 20),
      );

      // Draw label
      final labelPainter = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 10,
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      );
      labelPainter.layout(maxWidth: barWidth);
      labelPainter.paint(
        canvas,
        Offset(x + (barWidth * 0.6 - labelPainter.width) / 2, chartHeight + 10),
      );
    }
  }

  @override
  bool shouldRepaint(covariant BarChartPainter oldDelegate) {
    return journeys != oldDelegate.journeys ||
        carbon != oldDelegate.carbon ||
        energy != oldDelegate.energy ||
        trees != oldDelegate.trees;
  }
}

class PieChartPainter extends CustomPainter {
  final List<Journey> journeys;

  PieChartPainter({required this.journeys});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2.5;

    final paint = Paint()..style = PaintingStyle.fill;

    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
    ];

    double totalCarbon = 0;
    for (var journey in journeys) {
      totalCarbon += journey.carbonSaved;
    }

    if (totalCarbon == 0) return;

    double startAngle = -math.pi / 2;

    for (int i = 0; i < math.min(journeys.length, 6); i++) {
      final journey = journeys[i];
      final sweepAngle = (journey.carbonSaved / totalCarbon) * 2 * math.pi;

      paint.color = colors[i % colors.length];
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );

      startAngle += sweepAngle;
    }

    // Draw white circle in center for donut effect
    paint.color = Colors.white;
    canvas.drawCircle(center, radius * 0.5, paint);
  }

  @override
  bool shouldRepaint(covariant PieChartPainter oldDelegate) {
    return journeys != oldDelegate.journeys;
  }
}
