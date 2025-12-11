import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sansaar_mobile/core/router/app_router.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';

/// Scaffold with the editorial bottom tab bar.
/// Attendee gets 6 tabs (Discover/Search/Saved/Tickets/Alerts/Profile).
/// The coral dot above the active icon is the design signature.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  static const _tabs = [
    Routes.home,
    Routes.search,
    Routes.saved,
    Routes.tickets,
    Routes.notifications,
    Routes.profile,
  ];

  int _indexFor(BuildContext context) {
    final loc = GoRouterState.of(context).matchedLocation;
    final idx = _tabs.indexWhere((t) => loc.startsWith(t));
    return idx < 0 ? 0 : idx;
  }

  @override
  Widget build(BuildContext context) {
    final idx = _indexFor(context);
    return Scaffold(
      body: child,
      bottomNavigationBar: _AttendeeTabBar(
        currentIndex: idx,
        onTap: (i) => context.go(_tabs[i]),
      ),
    );
  }
}

class _AttendeeTabBar extends StatelessWidget {
  const _AttendeeTabBar({required this.currentIndex, required this.onTap});

  final int currentIndex;
  final void Function(int) onTap;

  static const _items = [
    _TabItem(icon: Icons.explore_outlined, activeIcon: Icons.explore, label: 'Discover'),
    _TabItem(icon: Icons.search, activeIcon: Icons.search, label: 'Search'),
    _TabItem(icon: Icons.bookmark_outline, activeIcon: Icons.bookmark, label: 'Saved'),
    _TabItem(icon: Icons.confirmation_number_outlined, activeIcon: Icons.confirmation_number, label: 'Tickets'),
    _TabItem(icon: Icons.notifications_outlined, activeIcon: Icons.notifications, label: 'Alerts'),
    _TabItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xF0FFFFFF),
            border: Border(top: BorderSide(color: Color(0x1F45464E), width: 0.5)),
          ),
          padding: EdgeInsets.only(top: 10, bottom: bottomPad + 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_items.length, (i) {
              final active = i == currentIndex;
              final item = _items[i];
              return GestureDetector(
                onTap: () => onTap(i),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // coral dot above active icon — design signature
                      Container(
                        width: 5,
                        height: 5,
                        margin: const EdgeInsets.only(bottom: 3),
                        decoration: BoxDecoration(
                          color: active ? AppColors.coral : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Icon(
                        active ? item.activeIcon : item.icon,
                        size: 22,
                        color: active ? AppColors.navy : AppColors.textMuted,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                          color: active ? AppColors.navy : AppColors.textMuted,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _TabItem {
  const _TabItem({required this.icon, required this.activeIcon, required this.label});
  final IconData icon;
  final IconData activeIcon;
  final String label;
}
