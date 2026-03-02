import 'package:aruna/core/di/injection.dart';
import 'package:aruna/domain/auth/auth_repository.dart';
import 'package:aruna/features/auth/widgets/phone_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../mocks/mocks.dart';

void main() {
  late MockAuthRepository mockAuthRepository;

  setUpAll(() {
    registerFallbackValues();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    sl.reset();
    mockAuthRepository = MockAuthRepository();
    sl.registerSingleton<AuthRepository>(mockAuthRepository);
  });

  tearDown(() {
    sl.reset();
  });

  testWidgets('PhoneScreen shows debug default phone in debug mode', (tester) async {
    when(() => mockAuthRepository.sendOtp(any())).thenAnswer((_) async {});

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PhoneScreen(onSubmitted: (_) {}),
        ),
      ),
    );

    expect(find.text('77000000000'), findsOneWidget);
  });

  testWidgets('PhoneScreen shows Получить код button', (tester) async {
    when(() => mockAuthRepository.sendOtp(any())).thenAnswer((_) async {});

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PhoneScreen(onSubmitted: (_) {}),
        ),
      ),
    );

    expect(find.text('Получить код'), findsOneWidget);
  });

  testWidgets('PhoneScreen has Введите номер телефона label', (tester) async {
    when(() => mockAuthRepository.sendOtp(any())).thenAnswer((_) async {});

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PhoneScreen(onSubmitted: (_) {}),
        ),
      ),
    );

    expect(find.text('Введите номер телефона'), findsOneWidget);
  });
}
