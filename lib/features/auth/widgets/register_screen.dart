import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../core/di/injection.dart';
import '../../../data/models/user.dart';
import '../../../domain/auth/auth_repository.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.phone,
    required this.onSuccess,
  });

  final String phone;
  final void Function(User user) onSuccess;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _role = 'passenger';
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    _error = null;
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Введите имя');
      return;
    }

    setState(() => _loading = true);
    try {
      final user = await sl<AuthRepository>().register(
        phone: widget.phone,
        name: name,
        role: _role,
      );
      await sl<AuthRepository>().saveUser(user);
      if (!mounted) return;
      widget.onSuccess(user);
    } catch (e) {
      if (!mounted) return;
      if (e is DioException && e.response?.statusCode == 409) {
        // Пользователь уже есть — авторизуем
        try {
          final user = await sl<AuthRepository>().getUserByPhone(widget.phone);
          if (user != null && mounted) {
            await sl<AuthRepository>().saveUser(user);
            widget.onSuccess(user);
            return;
          }
        } catch (_) {}
      }
      String errorText = 'Ошибка регистрации';
      if (e is DioException && e.response != null) {
        final data = e.response!.data;
        if (data is Map && data['message'] != null) {
          errorText = data['message'] as String;
        } else if (data is String) {
          errorText = data;
        }
      }
      setState(() {
        _error = errorText;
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
              'Новый пользователь. Заполните данные:',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Имя',
                hintText: 'Иван',
              ),
              validator: (v) => v == null || v.trim().isEmpty ? 'Введите имя' : null,
            ),
            const SizedBox(height: 24),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'passenger', label: Text('Пассажир'), icon: Icon(Icons.person)),
                ButtonSegment(value: 'driver', label: Text('Водитель'), icon: Icon(Icons.local_taxi)),
              ],
              selected: {_role},
              onSelectionChanged: (s) => setState(() => _role = s.first),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const Spacer(),
            FilledButton(
              onPressed: _loading ? null : _register,
              child: _loading
                  ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Зарегистрироваться'),
            ),
          ],
        ),
      ),
    );
  }
}
