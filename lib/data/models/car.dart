/// Модель автомобиля (API docs/API.md)
class Car {
  const Car({
    required this.id,
    required this.driverId,
    required this.model,
    required this.number,
    required this.color,
  });

  factory Car.fromJson(Map<String, dynamic> json) {
    return Car(
      id: json['id'] as String,
      driverId: json['driver_id'] as String,
      model: json['model'] as String,
      number: json['number'] as String,
      color: json['color'] as String,
    );
  }

  final String id;
  final String driverId;
  final String model;
  final String number;
  final String color;
}
