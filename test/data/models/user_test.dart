import 'package:aruna/data/models/user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('User', () {
    test('fromJson creates User correctly', () {
      final json = {
        'id': '550e8400-e29b-41d4-a716-446655440000',
        'phone': '77001234567',
        'name': 'Иван',
        'role': 'passenger',
        'is_active': false,
        'created_at': '2026-03-01T12:00:00Z',
      };

      final user = User.fromJson(json);

      expect(user.id, '550e8400-e29b-41d4-a716-446655440000');
      expect(user.phone, '77001234567');
      expect(user.name, 'Иван');
      expect(user.role, 'passenger');
      expect(user.isActive, false);
      expect(user.createdAt, '2026-03-01T12:00:00Z');
      expect(user.isPassenger, true);
      expect(user.isDriver, false);
    });

    test('fromJson defaults is_active to false when null', () {
      final json = {
        'id': 'id',
        'phone': '77001234567',
        'name': 'Test',
        'role': 'driver',
        'created_at': '2026-03-01T12:00:00Z',
      };

      final user = User.fromJson(json);

      expect(user.isActive, false);
      expect(user.isDriver, true);
      expect(user.isPassenger, false);
    });

    test('toJson returns correct map', () {
      const user = User(
        id: 'id',
        phone: '77001234567',
        name: 'Test',
        role: 'passenger',
        isActive: true,
        createdAt: '2026-03-01T12:00:00Z',
      );

      final json = user.toJson();

      expect(json['id'], 'id');
      expect(json['phone'], '77001234567');
      expect(json['name'], 'Test');
      expect(json['role'], 'passenger');
      expect(json['is_active'], true);
      expect(json['created_at'], '2026-03-01T12:00:00Z');
    });
  });
}
