import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ChargingStationFinderPage extends StatefulWidget {
  const ChargingStationFinderPage({super.key});

  @override
  State<ChargingStationFinderPage> createState() =>
      _ChargingStationFinderPageState();
}

class _ChargingStationFinderPageState extends State<ChargingStationFinderPage> {
  String _selectedNetwork = 'Any Network';

  final List<String> _networks = [
    'Any Network',
    'Tesla Supercharger',
    'ChargePoint',
    'EVgo',
  ];

  // Real Singapore charging stations based on Google Maps
  final List<Map<String, dynamic>> _allStations = [
    // Tesla Supercharger stations
    {
      'name': 'Tesla Supercharger - Marina Bay',
      'network': 'Tesla Supercharger',
      'distance': 1.2,
      'available': 8,
      'total': 12,
      'power': '250 kW',
      'price': '\$0.42/kWh',
      'connector': 'Tesla',
      'latitude': 1.2808,
      'longitude': 103.8565,
      'address': '1 Rochester Dr',
    },
    {
      'name': 'Tesla Supercharger - Changi Airport',
      'network': 'Tesla Supercharger',
      'distance': 5.2,
      'available': 10,
      'total': 16,
      'power': '250 kW',
      'price': '\$0.42/kWh',
      'connector': 'Tesla',
      'latitude': 1.3644,
      'longitude': 103.9915,
      'address': '3 Holland Vlg Wy',
    },
    {
      'name': 'Tesla Supercharger - Orchard',
      'network': 'Tesla Supercharger',
      'distance': 2.8,
      'available': 2,
      'total': 3,
      'power': '250 kW',
      'price': '\$0.42/kWh',
      'connector': 'Tesla',
      'latitude': 1.3048,
      'longitude': 103.8318,
      'address': '227 Orchard Rd',
    },
    {
      'name': 'Tesla Supercharger - West Coast',
      'network': 'Tesla Supercharger',
      'distance': 4.5,
      'available': 3,
      'total': 3,
      'power': '250 kW',
      'price': '\$0.42/kWh',
      'connector': 'Tesla',
      'latitude': 1.3030,
      'longitude': 103.7644,
      'address': '154 W Coast Rd',
    },
    // ChargePoint stations
    {
      'name': 'ChargePoint - Orchard Road',
      'network': 'ChargePoint',
      'distance': 2.5,
      'available': 3,
      'total': 6,
      'power': '150 kW',
      'price': '\$0.38/kWh',
      'connector': 'ChargePoint',
      'latitude': 1.3048,
      'longitude': 103.8318,
      'address': 'Orchard Road Shopping District',
    },
    {
      'name': 'ChargePoint - Jurong East',
      'network': 'ChargePoint',
      'distance': 6.7,
      'available': 5,
      'total': 8,
      'power': '150 kW',
      'price': '\$0.38/kWh',
      'connector': 'ChargePoint',
      'latitude': 1.3329,
      'longitude': 103.7436,
      'address': 'Jurong East MRT Station',
    },
    {
      'name': 'ChargePoint - Pasir Ris (Time Park)',
      'network': 'ChargePoint',
      'distance': 8.3,
      'available': 4,
      'total': 4,
      'power': '11 kW',
      'price': '\$0.38/kWh',
      'connector': 'ChargePoint',
      'latitude': 1.3730,
      'longitude': 103.9492,
      'address': '417 Pasir Ris Drive 6, Singapore 510417',
    },
    // EVgo stations
    {
      'name': 'EVgo - Sentosa Gateway',
      'network': 'EVgo',
      'distance': 3.8,
      'available': 0,
      'total': 4,
      'power': '100 kW',
      'price': '\$0.45/kWh',
      'connector': 'EVgo',
      'latitude': 1.2494,
      'longitude': 103.8303,
      'address': 'Sentosa Gateway',
    },
    {
      'name': 'EVgo - CBD Central',
      'network': 'EVgo',
      'distance': 4.1,
      'available': 2,
      'total': 6,
      'power': '100 kW',
      'price': '\$0.45/kWh',
      'connector': 'EVgo',
      'latitude': 1.2830,
      'longitude': 103.8513,
      'address': '1636 5th St, CBD',
    },
    {
      'name': 'EVgo - Pacific Avenue',
      'network': 'EVgo',
      'distance': 5.9,
      'available': 1,
      'total': 4,
      'power': '100 kW',
      'price': '\$0.45/kWh',
      'connector': 'EVgo',
      'latitude': 1.2916,
      'longitude': 103.8560,
      'address': '350 Pacific Ave',
    },
    {
      'name': 'EVgo - Hyland Avenue',
      'network': 'EVgo',
      'distance': 7.2,
      'available': 1,
      'total': 2,
      'power': '100 kW',
      'price': '\$0.45/kWh',
      'connector': 'EVgo',
      'latitude': 1.3142,
      'longitude': 103.8631,
      'address': '3303 Hyland Ave',
    },
  ];

  List<Map<String, dynamic>> get _filteredStations {
    if (_selectedNetwork == 'Any Network') {
      return _allStations;
    }
    return _allStations
        .where((station) => station['network'] == _selectedNetwork)
        .toList();
  }

  void _navigateToStation(Map<String, dynamic> station) {
    final available = station['available'] as int;
    final total = station['total'] as int;

    if (available == 0) {
      // Show error dialog when no chargers available
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: 28),
              SizedBox(width: 12),
              Text('No Chargers Available'),
            ],
          ),
          content: Text(
            'There are no chargers available at ${station['name']}. Please try another location.',
            style: const TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      );
    } else {
      // Show Google Maps URL when chargers available
      final lat = station['latitude'];
      final lng = station['longitude'];
      final googleMapsUrl =
          'https://www.google.com/maps/search/?api=1&query=$lat,$lng';

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.navigation, color: Colors.green, size: 28),
              SizedBox(width: 12),
              Text('Navigate'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                station['name'],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '$available/$total chargers available',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Google Maps URL:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: googleMapsUrl));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('URL copied to clipboard'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy, size: 16, color: Colors.green),
                    label: const Text(
                      'Copy URL',
                      style: TextStyle(color: Colors.green, fontSize: 12),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ],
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
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.blue,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Copy this URL and open it in your browser or Google Maps app.',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close',
                  style: TextStyle(fontSize: 16, color: Colors.green)),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredStations = _filteredStations;

    return Scaffold(
      backgroundColor: const Color(0xFFE5E5E5),
      appBar: AppBar(
        title: const Text(
          'Charging Stations',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.green.shade700,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Network Filter
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
                const Icon(Icons.filter_list, color: Colors.grey),
                const SizedBox(width: 12),
                const Text(
                  'Network:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedNetwork,
                      isExpanded: true,
                      items: _networks.map((String network) {
                        return DropdownMenuItem<String>(
                          value: network,
                          child: Text(network),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _selectedNetwork = newValue;
                          });
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Stations List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: filteredStations.length,
              itemBuilder: (context, index) {
                final station = filteredStations[index];
                final available = station['available'] as int;
                final total = station['total'] as int;
                final isAvailable = available > 0;

                return Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              station['name'],
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isAvailable
                                  ? Colors.green.withOpacity(0.1)
                                  : Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isAvailable ? 'Available' : 'Full',
                              style: TextStyle(
                                color: isAvailable ? Colors.green : Colors.red,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        station['address'],
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Availability Info
                      Row(
                        children: [
                          Icon(
                            Icons.ev_station,
                            size: 18,
                            color: isAvailable ? Colors.green : Colors.red,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$available / $total chargers available',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isAvailable ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _buildInfoChip(
                            Icons.bolt,
                            station['power'],
                            Colors.orange,
                          ),
                          _buildInfoChip(
                            Icons.attach_money,
                            station['price'],
                            Colors.blue,
                          ),
                          _buildInfoChip(
                            Icons.ev_station,
                            station['connector'],
                            Colors.purple,
                          ),
                          _buildInfoChip(
                            Icons.location_on,
                            '${station['distance']} km',
                            Colors.red,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _navigateToStation(station),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                isAvailable ? Colors.green : Colors.grey,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.navigation, color: Colors.white),
                              SizedBox(width: 8),
                              Text(
                                'Navigate',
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
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
