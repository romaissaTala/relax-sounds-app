// lib/core/widgets/main_shell.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:relax_sounds_app/core/constants/app_colors.dart';
import 'package:relax_sounds_app/core/widgets/glass_container.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    
    return Scaffold(
      backgroundColor: AppColors.background,
      body: child,
      bottomNavigationBar: GlassContainer(
        borderRadius: BorderRadius.zero,
        padding: EdgeInsets.zero,
        child: NavigationBar(
          backgroundColor: Colors.transparent,
          selectedIndex: _locationToIndex(location),
          onDestinationSelected: (i) => _indexToRoute(context, i),
          indicatorColor: AppColors.primary.withOpacity(0.2),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: AppColors.textMuted),
              selectedIcon: Icon(Icons.home, color: AppColors.primary),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined, color: AppColors.textMuted),
              selectedIcon: Icon(Icons.bar_chart, color: AppColors.primary),
              label: 'Statistics',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined, color: AppColors.textMuted),
              selectedIcon: Icon(Icons.settings, color: AppColors.primary),
              label: 'Settings',
            ),
          ],
          labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        ),
      ),
    );
  }
  
  int _locationToIndex(String location) {
    if (location.startsWith('/statistics')) return 1;
    if (location.startsWith('/settings')) return 2;
    return 0;
  }
  
  void _indexToRoute(BuildContext context, int index) {
    switch (index) {
      case 0: context.go('/home');
      case 1: context.go('/statistics');
      case 2: context.go('/settings');
    }
  }
}