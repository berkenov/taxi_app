import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_routes.dart';
import '../../data/models/user.dart';
import 'widgets/otp_screen.dart';
import 'widgets/phone_screen.dart';
import 'widgets/register_screen.dart';

/// Экран авторизации: телефон → OTP → User или регистрация
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  AuthStep _step = AuthStep.phone;
  String _phone = '';

  void _onPhoneSubmitted(String phone) {
    setState(() {
      _phone = phone;
      _step = AuthStep.otp;
    });
  }

  void _onOtpVerified(User user) {
    context.go(AppRoutes.home);
  }

  void _onNeedRegistration() {
    setState(() => _step = AuthStep.register);
  }

  void _onRegisterSuccess(User user) {
    context.go(AppRoutes.home);
  }

  void _onBack() {
    setState(() {
      if (_step == AuthStep.otp) {
        _step = AuthStep.phone;
        _phone = '';
      } else if (_step == AuthStep.register) {
        _step = AuthStep.otp;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_step.title),
        leading: _step != AuthStep.phone
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _onBack,
              )
            : null,
      ),
      body: switch (_step) {
        AuthStep.phone => PhoneScreen(onSubmitted: _onPhoneSubmitted),
        AuthStep.otp => OtpScreen(
            phone: _phone,
            onVerified: _onOtpVerified,
            onNeedRegistration: _onNeedRegistration,
          ),
        AuthStep.register => RegisterScreen(
            phone: _phone,
            onSuccess: _onRegisterSuccess,
          ),
      },
    );
  }
}

enum AuthStep {
  phone,
  otp,
  register,
}

extension on AuthStep {
  String get title => switch (this) {
        AuthStep.phone => 'Вход',
        AuthStep.otp => 'Код подтверждения',
        AuthStep.register => 'Регистрация',
      };
}
