import 'package:aruna/data/models/car.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Car', () {
    test('fromJson creates Car correctly', () {
      final json = {
        'id': '660e8400-e29b-41d4-a716-446655440001',
        'driver_id': '550e8400-e29b-41d4-a716-446655440000',
        'model': 'Toyota Camry',
        'number': '777 ABC 01',
        'color': 'Белый',
      };

      final car = Car.fromJson(json);

      expect(car.id, '660e8400-e29b-41d4-a716-446655440001');
      expect(car.driverId, '550e8400-e29b-41d4-a716-446655440000');
      expect(car.model, 'Toyota Camry');
      expect(car.number, '777 ABC 01');
      expect(car.color, 'Белый');
    });
  });
}
