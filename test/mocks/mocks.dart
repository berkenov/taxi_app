import 'package:aruna/domain/auth/auth_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void registerFallbackValues() {
  registerFallbackValue('');
}
