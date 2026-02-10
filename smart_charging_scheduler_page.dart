import 'package:flutter/material.dart';

class SmartChargingSchedulerPage extends StatefulWidget {
  const SmartChargingSchedulerPage({super.key});

  @override
  State<SmartChargingSchedulerPage> createState() =>
      _SmartChargingSchedulerPageState();
}

class _SmartChargingSchedulerPageState
    extends State<SmartChargingSchedulerPage> {
  double _targetChargeLevel = 80.0;
  TimeOfDay _departureTime = const TimeOfDay(hour: 8, minute: 0);

  // Electricity rates
  final double _offPeakRate = 0.15; // $0.15/kWh (9 PM - 7 AM)
  final double _midPeakRate = 0.25; // $0.25/kWh (11 AM - 5 PM)
  final double _peakRate = 0.40; // $0.40/kWh (7 AM - 11 AM, 5 PM - 9 PM)

  /// Determine rate period based on hour
  String _getRatePeriod(int hour) {
    if (hour >= 21 || hour < 7) {
      return 'Off-Peak';
    } else if (hour >= 11 && hour < 17) {
      return 'Mid-Peak';
    } else {
      return 'Peak';
    }
  }

  /// Get rate for a specific hour
  double _getHourlyRate(int hour) {
    if (hour >= 21 || hour < 7) {
      return _offPeakRate;
    } else if (hour >= 11 && hour < 17) {
      return _midPeakRate;
    } else {
      return _peakRate;
    }
  }

  /// Calculate charging cost based on target charge level and departure time
  Map<String, dynamic> _calculateChargingCost() {
    // Assume battery capacity is 75 kWh
    const batteryCapacity = 75.0;

    // Current battery level (assume 20%)
    const currentBatteryLevel = 20.0;

    // Energy needed to reach target charge level
    final energyNeeded =
        batteryCapacity * ((_targetChargeLevel - currentBatteryLevel) / 100);

    // Departure hour
    final departureHour = _departureTime.hour;

    // Calculate optimal charging window (always prefer off-peak)
    String chargingWindow;
    double chargingRate;
    String ratePeriod;

    // If departure is before 7 AM, charge during night (off-peak)
    if (departureHour < 7) {
      chargingWindow =
          '9:00 PM - ${departureHour.toString().padLeft(2, '0')}:00 AM';
      chargingRate = _offPeakRate;
      ratePeriod = 'Off-Peak';
    }
    // If departure is between 7 AM - 9 PM, charge during previous night (off-peak)
    else if (departureHour >= 7 && departureHour < 21) {
      chargingWindow = '9:00 PM - 7:00 AM';
      chargingRate = _offPeakRate;
      ratePeriod = 'Off-Peak';
    }
    // If departure is between 9 PM - midnight, charge immediately (off-peak)
    else {
      chargingWindow =
          '${departureHour.toString().padLeft(2, '0')}:00 PM - 7:00 AM';
      chargingRate = _offPeakRate;
      ratePeriod = 'Off-Peak';
    }

    // Calculate cost
    final estimatedCost = energyNeeded * chargingRate;

    // Calculate savings vs peak rate
    final peakCost = energyNeeded * _peakRate;
    final savings = peakCost - estimatedCost;

    return {
      'energyNeeded': energyNeeded,
      'chargingWindow': chargingWindow,
      'chargingRate': chargingRate,
      'ratePeriod': ratePeriod,
      'estimatedCost': estimatedCost,
      'peakCost': peakCost,
      'savings': savings,
    };
  }

  Future<void> _selectDepartureTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _departureTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.green.shade700,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _departureTime) {
      setState(() {
        _departureTime = picked;
      });
    }
  }

  void _saveSchedule() {
    final results = _calculateChargingCost();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 12),
            Text('Schedule Saved!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your charging schedule has been saved successfully.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            _buildSummaryRow(
              'Target Charge',
              '${_targetChargeLevel.toStringAsFixed(0)}%',
            ),
            const SizedBox(height: 8),
            _buildSummaryRow(
              'Departure Time',
              '${_departureTime.hour.toString().padLeft(2, '0')}:${_departureTime.minute.toString().padLeft(2, '0')} ${_departureTime.period == DayPeriod.am ? 'AM' : 'PM'}',
            ),
            const SizedBox(height: 8),
            _buildSummaryRow(
              'Charging Window',
              results['chargingWindow'],
            ),
            const SizedBox(height: 8),
            _buildSummaryRow(
              'Estimated Cost',
              '\$${results['estimatedCost'].toStringAsFixed(2)}',
            ),
            const SizedBox(height: 8),
            _buildSummaryRow(
              'Savings',
              '\$${results['savings'].toStringAsFixed(2)}',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = _calculateChargingCost();

    return Scaffold(
      backgroundColor: const Color(0xFFE5E5E5),
      appBar: AppBar(
        title: const Text(
          'Smart Charging Scheduler',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.green.shade700,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Electricity Rates
            Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Electricity Rates',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildRateCard(
                    'Off-Peak',
                    '9:00 PM - 7:00 AM',
                    '\$0.15/kWh',
                    Colors.green,
                    Icons.nightlight_round,
                  ),
                  const SizedBox(height: 12),
                  _buildRateCard(
                    'Mid-Peak',
                    '11:00 AM - 5:00 PM',
                    '\$0.25/kWh',
                    Colors.orange,
                    Icons.wb_sunny,
                  ),
                  const SizedBox(height: 12),
                  _buildRateCard(
                    'Peak',
                    '7:00 AM - 11:00 AM\n5:00 PM - 9:00 PM',
                    '\$0.4/kWh',
                    Colors.red,
                    Icons.trending_up,
                  ),
                ],
              ),
            ),

            // Target Charge Level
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
                    'Target Charge Level: ${_targetChargeLevel.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Slider(
                    value: _targetChargeLevel,
                    min: 20,
                    max: 100,
                    divisions: 16,
                    activeColor: Colors.green,
                    label: '${_targetChargeLevel.toStringAsFixed(0)}%',
                    onChanged: (value) {
                      setState(() {
                        _targetChargeLevel = value;
                      });
                    },
                  ),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('20%'),
                      Text('100%'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline,
                            color: Colors.blue.shade700, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Charging to ${_targetChargeLevel.toStringAsFixed(0)}% extends battery life',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.blue.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Departure Time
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
                    'Departure Time',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: _selectDepartureTime,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time,
                              color: Colors.green, size: 28),
                          const SizedBox(width: 16),
                          Text(
                            '${_departureTime.hour.toString().padLeft(2, '0')}:${_departureTime.minute.toString().padLeft(2, '0')} ${_departureTime.period == DayPeriod.am ? 'AM' : 'PM'}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.edit, color: Colors.grey),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Estimated Cost Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.green.shade700,
                    Colors.green.shade500,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text(
                    'Estimated Cost',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '\$${results['estimatedCost'].toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Charging during ${results['ratePeriod'].toLowerCase()} hours',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.savings,
                            color: Colors.white, size: 24),
                        const SizedBox(width: 12),
                        Text(
                          'Save \$${results['savings'].toStringAsFixed(2)} vs peak hours',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Optimal Charging Window
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.green, width: 2),
              ),
              child: Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.schedule, color: Colors.green, size: 28),
                      SizedBox(width: 12),
                      Text(
                        'Optimal Charging Window',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    results['chargingWindow'],
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '(${results['ratePeriod']})',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Save Button
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveSchedule,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.save, color: Colors.white),
                    SizedBox(width: 12),
                    Text(
                      'Save Charging Schedule',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildRateCard(
    String title,
    String time,
    String rate,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            rate,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
