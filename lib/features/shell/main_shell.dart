import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injection.dart';
import '../../data/models/user.dart';
import '../../domain/auth/auth_repository.dart';
import '../../domain/cars/cars_repository.dart';
import '../../features/driver/dashboard_screen.dart';
import '../../features/driver/driver_history_screen.dart';
import '../../features/passenger/favorites_history_screen.dart';
import '../../features/passenger/order_map_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../core/router/app_routes.dart';

/// Оболочка с bottom nav — разная навигация для пассажира и водителя
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  User? _user;
  bool _loading = true;
  String? _redirect;
  bool _driverHasCars = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await sl<AuthRepository>().getSavedUser();
    if (!mounted) return;
    if (user == null) {
      setState(() => _redirect = AppRoutes.auth);
      return;
    }
    bool driverHasCars = true;
    if (user.isDriver) {
      final cars = await sl<CarsRepository>().getCarsByDriver(user.id);
      if (!mounted) return;
      driverHasCars = cars.isNotEmpty;
    }
    setState(() {
      _user = user;
      _driverHasCars = driverHasCars;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_redirect != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(_redirect!);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_loading || _user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isPassenger = _user!.isPassenger;
    final navItems = isPassenger ? _passengerNavItems : _driverNavItems;
    final screens = isPassenger ? _passengerScreens : _driverScreens;
    final showAddCarBanner = !isPassenger && !_driverHasCars;

    return Scaffold(
      body: Column(
        children: [
          if (showAddCarBanner)
            Material(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: InkWell(
                onTap: () => context.push(AppRoutes.addCar),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Icon(Icons.directions_car, color: Theme.of(context).colorScheme.onPrimaryContainer),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Укажи авто — без машины нельзя принимать заказы',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onPrimaryContainer),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: screens,
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: navItems
            .map((e) => NavigationDestination(
                  icon: Icon(e.icon),
                  label: e.label,
                ))
            .toList(),
      ),
    );
  }

  static const _passengerNavItems = [
    (icon: Icons.map, label: 'Заказать'),
    (icon: Icons.history, label: 'Частые и история'),
    (icon: Icons.person, label: 'Профиль'),
  ];

  static const _driverNavItems = [
    (icon: Icons.dashboard, label: 'Дешборд'),
    (icon: Icons.history, label: 'История'),
    (icon: Icons.person, label: 'Профиль'),
  ];

  List<Widget> get _passengerScreens => [
        const OrderMapScreen(),
        const FavoritesHistoryScreen(),
        ProfileScreen(onUserUpdated: _onUserUpdated),
      ];

  List<Widget> get _driverScreens => [
        const DashboardScreen(),
        const DriverHistoryScreen(),
        ProfileScreen(onUserUpdated: _onUserUpdated),
      ];

  Future<void> _onUserUpdated(User user) async {
    bool driverHasCars = true;
    if (user.isDriver) {
      final cars = await sl<CarsRepository>().getCarsByDriver(user.id);
      if (!mounted) return;
      driverHasCars = cars.isNotEmpty;
    }
    if (!mounted) return;
    setState(() {
      _user = user;
      _driverHasCars = driverHasCars;
      _selectedIndex = 0;
    });
  }

}
