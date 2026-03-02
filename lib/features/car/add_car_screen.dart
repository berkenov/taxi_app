import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injection.dart';
import '../../core/router/app_routes.dart';
import '../../domain/auth/auth_repository.dart';
import '../../domain/cars/cars_repository.dart';

/// Экран добавления машины для водителя
class AddCarScreen extends StatefulWidget {
  const AddCarScreen({super.key});

  @override
  State<AddCarScreen> createState() => _AddCarScreenState();
}

class _AddCarScreenState extends State<AddCarScreen> {
  final _modelController = TextEditingController();
  final _numberController = TextEditingController();
  final _colorController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _modelController.dispose();
    _numberController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    _error = null;
    if (!_formKey.currentState!.validate()) return;

    final user = await sl<AuthRepository>().getSavedUser();
    if (!mounted) return;
    if (user == null || !user.isDriver) {
      // ignore: use_build_context_synchronously
      context.go(AppRoutes.home);
      return;
    }

    setState(() => _loading = true);
    try {
      await sl<CarsRepository>().createCar(
        driverId: user.id,
        model: _modelController.text.trim(),
        number: _numberController.text.trim(),
        color: _colorController.text.trim(),
      );
      if (!mounted) return;
      // ignore: use_build_context_synchronously
      context.go(AppRoutes.home);
    } catch (e) {
      if (!mounted) return;
      String msg = 'Ошибка добавления авто';
      if (e is DioException && e.response?.data != null) {
        final d = e.response!.data;
        if (d is Map && d['message'] != null) msg = d['message'] as String;
      }
      setState(() {
        _error = msg;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Добавить машину'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Text(
                'Без машины нельзя принимать заказы. Добавь авто, когда будешь готов.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _modelController,
                decoration: const InputDecoration(
                  labelText: 'Марка и модель',
                  hintText: 'Toyota Camry',
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Введите модель' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _numberController,
                decoration: const InputDecoration(
                  labelText: 'Гос. номер',
                  hintText: '777 ABC 01',
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Введите номер' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _colorController,
                decoration: const InputDecoration(
                  labelText: 'Цвет',
                  hintText: 'Белый',
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Введите цвет' : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const Spacer(),
              FilledButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Добавить'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
