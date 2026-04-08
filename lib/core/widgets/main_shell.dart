// lib/core/widgets/main_shell.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:relax_sounds_app/core/constants/app_colors.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final selectedIndex = _locationToIndex(location);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Page content ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(bottom: 70),
            child: child,
          ),

          // ── Floating bottom bar ───────────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _PopOutNavBar(
              selectedIndex: selectedIndex,
              onTap: (i) => _indexToRoute(context, i),
            ),
          ),
        ],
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
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/statistics');
        break;
      case 2:
        context.go('/settings');
        break;
    }
  }
}

// ─────────────────────────────────────────────────────────────
// Bar widget
// ─────────────────────────────────────────────────────────────
class _PopOutNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _PopOutNavBar({
    required this.selectedIndex,
    required this.onTap,
  });

  static const _items = [
    _NavItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: 'Home'),
    _NavItem(
        icon: Icons.bar_chart_outlined,
        activeIcon: Icons.bar_chart_rounded,
        label: 'My Sleep'),
    _NavItem(
        icon: Icons.settings_outlined,
        activeIcon: Icons.settings_rounded,
        label: 'Settings'),
  ];

  // Sizes — tweak these to taste
  static const double _barHeight = 56.0; // height of the visible bar
  static const double _popHeight = 20.0; // how far circle pops above bar
  static const double _circleDiam = 50.0; // active icon circle diameter
  static const double _totalHeight = _barHeight + _popHeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _totalHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // ── Bar background ─────────────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _barHeight,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(22),
                topRight: Radius.circular(22),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C1A3A).withOpacity(0.85),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(22),
                      topRight: Radius.circular(22),
                    ),
                    border: Border(
                      top: BorderSide(
                        color: Colors.white.withOpacity(0.09),
                        width: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Items row ──────────────────────────────────────
          Positioned.fill(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(_items.length, (i) {
                return _NavBarItem(
                  item: _items[i],
                  isSelected: selectedIndex == i,
                  onTap: () => onTap(i),
                  barHeight: _barHeight,
                  circleDiam: _circleDiam,
                  popHeight: _popHeight,
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Single nav item
// ─────────────────────────────────────────────────────────────
class _NavBarItem extends StatelessWidget {
  final _NavItem item;
  final bool isSelected;
  final VoidCallback onTap;
  final double barHeight;
  final double circleDiam;
  final double popHeight;

  const _NavBarItem({
    required this.item,
    required this.isSelected,
    required this.onTap,
    required this.barHeight,
    required this.circleDiam,
    required this.popHeight,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 90,
        height: barHeight + popHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // ── Bottom area: label always visible ────────────
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: barHeight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Reserve space for circle on active tab
                  if (isSelected)
                    SizedBox(height: circleDiam * 0.4)
                  else
                    Icon(item.icon, color: AppColors.textMuted, size: 22),

                  const SizedBox(height: 2),

                  Text(
                    item.label,
                    style: GoogleFonts.outfit(
                      fontSize: 10,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w400,
                      color:
                          isSelected ? AppColors.primary : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),

            // ── Active: circle pops above bar top ────────────
            if (isSelected)
              Positioned(
                // half above, half inside the bar
                bottom: barHeight - (circleDiam / 2),
                left: (90 - circleDiam) / 2,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.7, end: 1.0),
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutBack,
                  builder: (_, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: Container(
                    width: circleDiam,
                    height: circleDiam,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.primary, AppColors.primaryLight],
                      ),
                      // This border is the same colour as the bar —
                      // creates the illusion the bar "wraps" around it
                      border: Border.all(
                        color: const Color(0xFF1C1A3A),
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.5),
                          blurRadius: 14,
                          spreadRadius: 1,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(
                      item.activeIcon,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Data class
// ─────────────────────────────────────────────────────────────
class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
