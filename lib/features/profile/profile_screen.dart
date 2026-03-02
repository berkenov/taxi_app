import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injection.dart';
import '../../core/router/app_routes.dart';
import '../../data/models/user.dart';
import '../../domain/auth/auth_repository.dart';

/// Профиль пользователя — можно менять роль, от этого меняется навигация
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.onUserUpdated,
  });

  final Future<void> Function(User user)? onUserUpdated;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? _user;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await sl<AuthRepository>().getSavedUser();
    if (!mounted) return;
    setState(() => _user = user);
  }

  Future<void> _onRoleChanged(String newRole) async {
    if (_user == null || _user!.role == newRole) return;

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final updated = await sl<AuthRepository>().updateUser(_user!.id, role: newRole);
      await sl<AuthRepository>().saveUser(updated);
      if (!mounted) return;
      await widget.onUserUpdated?.call(updated);
      setState(() {
        _user = updated;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      String msg = 'Ошибка смены роли';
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
    if (_user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final user = _user!;
    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            Text(
              user.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(user.phone, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 24),
            Text(
              'Роль',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'passenger', label: Text('Пассажир'), icon: Icon(Icons.person)),
                ButtonSegment(value: 'driver', label: Text('Водитель'), icon: Icon(Icons.local_taxi)),
              ],
              selected: {user.role},
              onSelectionChanged: (s) => _onRoleChanged(s.first),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            if (_loading) ...[
              const SizedBox(height: 16),
              const Center(child: CircularProgressIndicator()),
            ],
            const Spacer(),
            FilledButton.icon(
              onPressed: _loading
                  ? null
                  : () async {
                      await sl<AuthRepository>().logout();
                      if (!context.mounted) return;
                      context.go(AppRoutes.auth);
                    },
              icon: const Icon(Icons.logout),
              label: const Text('Выйти'),
            ),
          ],
        ),
      ),
    );
  }
}
