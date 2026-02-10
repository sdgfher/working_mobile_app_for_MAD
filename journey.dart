/// Journey Model
/// Represents a saved journey with route details and environmental metrics
/// Values are rounded to 1 decimal place for accurate display totals
class Journey {
  final String id;
  final String startLocation;
  final String destination;
  final double vehicleEfficiency; // km per kWh
  final double batteryLevel; // percentage (0-100)
  final double distance; // km
  final double energyConsumed; // kWh (rounded to 1 decimal)
  final double carbonSaved; // kg CO2 (rounded to 1 decimal)
  final DateTime timestamp;

  Journey({
    required this.id,
    required this.startLocation,
    required this.destination,
    required this.vehicleEfficiency,
    required this.batteryLevel,
    required this.distance,
    required this.energyConsumed,
    required this.carbonSaved,
    required this.timestamp,
  });

  /// Round to 1 decimal place
  static double _roundToOneDecimal(double value) {
    return (value * 10).round() / 10;
  }

  /// Calculate energy consumed based on distance and efficiency
  /// Returns value rounded to 1 decimal place
  static double calculateEnergy(double distance, double efficiency) {
    if (efficiency == 0) return 0;
    final energy = distance / efficiency;
    return _roundToOneDecimal(energy);
  }

  /// Calculate carbon saved (assuming 0.17 kg CO2 per km for petrol car)
  /// Returns value rounded to 1 decimal place
  static double calculateCarbonSaved(double distance) {
    final carbon = distance * 0.17; // 0.17 kg CO2 per km
    return _roundToOneDecimal(carbon);
  }

  /// Get time ago string (e.g., "2 hours ago", "Yesterday")
  String getTimeAgo() {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
    } else {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    }
  }

  /// Get route display string (e.g., "Marina Bay → Sentosa")
  String getRouteDisplay() {
    return '$startLocation → $destination';
  }

  /// Convert to Map for storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'startLocation': startLocation,
      'destination': destination,
      'vehicleEfficiency': vehicleEfficiency,
      'batteryLevel': batteryLevel,
      'distance': distance,
      'energyConsumed': energyConsumed,
      'carbonSaved': carbonSaved,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Create from Map
  factory Journey.fromMap(Map<String, dynamic> map) {
    return Journey(
      id: map['id'] as String,
      startLocation: map['startLocation'] as String,
      destination: map['destination'] as String,
      vehicleEfficiency: map['vehicleEfficiency'] as double,
      batteryLevel: map['batteryLevel'] as double,
      distance: map['distance'] as double,
      energyConsumed: map['energyConsumed'] as double,
      carbonSaved: map['carbonSaved'] as double,
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }

  /// Copy with method for creating modified copies
  Journey copyWith({
    String? id,
    String? startLocation,
    String? destination,
    double? vehicleEfficiency,
    double? batteryLevel,
    double? distance,
    double? energyConsumed,
    double? carbonSaved,
    DateTime? timestamp,
  }) {
    return Journey(
      id: id ?? this.id,
      startLocation: startLocation ?? this.startLocation,
      destination: destination ?? this.destination,
      vehicleEfficiency: vehicleEfficiency ?? this.vehicleEfficiency,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      distance: distance ?? this.distance,
      energyConsumed: energyConsumed ?? this.energyConsumed,
      carbonSaved: carbonSaved ?? this.carbonSaved,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  String toString() {
    return 'Journey(id: $id, route: ${getRouteDisplay()}, distance: ${distance}km, energy: ${energyConsumed}kWh, carbon: ${carbonSaved}kg CO2)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Journey && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
