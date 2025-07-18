class Vehicle {
  final String id;
  final String name;
  final String type; // 'vehicle' or 'machinery'
  final String brand;
  final String model;
  final String plate;
  final String status;
  final double? fuelCapacity;
  final String? currentLocation;

  const Vehicle({
    required this.id,
    required this.name,
    required this.type,
    required this.brand,
    required this.model,
    required this.plate,
    required this.status,
    this.fuelCapacity,
    this.currentLocation,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? 'vehicle',
      brand: json['brand'] ?? '',
      model: json['model'] ?? '',
      plate: json['plate'] ?? '',
      status: json['status'] ?? 'available',
      fuelCapacity: json['fuel_capacity']?.toDouble(),
      currentLocation: json['current_location'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'brand': brand,
      'model': model,
      'plate': plate,
      'status': status,
      'fuel_capacity': fuelCapacity,
      'current_location': currentLocation,
    };
  }
}
