import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/di/injection.dart';
import '../../../data/models/user.dart';
import '../../../domain/auth/auth_repository.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({
    super.key,
    required this.phone,
    required this.onVerified,
    required this.onNeedRegistration,
  });

  final String phone;
  final void Function(User user) onVerified;
  final VoidCallback onNeedRegistration;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _controller = TextEditingController(
    text: kDebugMode ? '0000' : null,
  );
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    _error = null;
    final code = _controller.text.trim();
    if (code.length != 4) {
      setState(() => _error = 'Введите 4 цифры');
      return;
    }

    setState(() => _loading = true);
    try {
      final user = await sl<AuthRepository>().verifyOtp(widget.phone, code);
      if (!mounted) return;
      if (user != null) {
        await sl<AuthRepository>().saveUser(user);
        widget.onVerified(user);
      } else {
        widget.onNeedRegistration();
      }
    } catch (e) {
      if (!mounted) return;
      String msg = 'Ошибка';
      if (e is DioException && e.response?.data != null) {
        final d = e.response!.data;
        if (d is Map && d['message'] != null) {
          msg = d['message'] as String;
        } else if (d is String) {
          msg = d;
        }
      } else if (e is DioException && e.message != null) {
        msg = e.message!;
      }
      setState(() {
        _error = msg;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          Text(
            'Код отправлен в WhatsApp на ${widget.phone}',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _controller,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
            decoration: const InputDecoration(
              hintText: '1234',
            ),
            onChanged: (_) => setState(() => _error = null),
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const Spacer(),
          FilledButton(
            onPressed: _loading ? null : _verify,
            child: _loading
                ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Подтвердить'),
          ),
        ],
      ),
    );
  }
}
