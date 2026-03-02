import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/di/injection.dart';
import '../../../core/utils/phone_utils.dart';
import '../../../domain/auth/auth_repository.dart';

class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key, required this.onSubmitted});

  final void Function(String phone) onSubmitted;

  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  final _controller = TextEditingController(
    text: kDebugMode ? '77000000000' : null,
  );
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    _error = null;
    if (!_formKey.currentState!.validate()) return;

    final phone = normalizePhone(_controller.text);
    if (phone.length != 11 || !phone.startsWith('7')) {
      setState(() => _error = 'Введите номер в формате 7XXXXXXXXXX');
      return;
    }

    setState(() => _loading = true);
    try {
      await sl<AuthRepository>().sendOtp(phone);
      if (!mounted) return;
      widget.onSubmitted(phone);
    } catch (e) {
      if (!mounted) return;
      String msg = 'Ошибка отправки кода';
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
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            Text(
              'Введите номер телефона',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _controller,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(11),
                TextInputFormatter.withFunction((old, new_) {
                  if (new_.text.isEmpty) return new_;
                  if (!new_.text.startsWith('7')) {
                    return TextEditingValue(
                      text: '7${new_.text.replaceFirst(RegExp(r'^0*'), '')}',
                      selection: TextSelection.collapsed(offset: '7${new_.text}'.length),
                    );
                  }
                  return new_;
                }),
              ],
              decoration: const InputDecoration(
                hintText: '77001234567',
                prefixText: '+',
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Введите номер';
                final p = normalizePhone(v);
                if (p.length != 11) return 'Номер должен содержать 11 цифр';
                return null;
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const Spacer(),
            FilledButton(
              onPressed: _loading ? null : _submit,
              child: _loading ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Получить код'),
            ),
          ],
        ),
      ),
    );
  }
}
