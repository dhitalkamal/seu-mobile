import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sansaar_mobile/core/mode/app_mode_provider.dart';
import 'package:sansaar_mobile/core/router/app_router.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';

/// Scaffold that switches tab bar layout based on the current AppMode.
class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(appModeProvider);
    return Scaffold(
      body: child,
      bottomNavigationBar: mode == AppMode.volunteer
          ? _VolunteerTabBar(context: context)
          : _AttendeeTabBar(context: context),
    );
  }
}

// ── Attendee: 5 tabs ──────────────────────────────────────────────────────────

class _AttendeeTabBar extends StatelessWidget {
  const _AttendeeTabBar({required this.context});
  final BuildContext context;

  static const _tabs = [
    Routes.home,
    Routes.search,
    Routes.saved,
    Routes.tickets,
    Routes.profile,
  ];

  static const _items = [
    _TabItem(icon: Icons.explore_outlined, activeIcon: Icons.explore, label: 'Discover'),
    _TabItem(icon: Icons.search, activeIcon: Icons.search, label: 'Search'),
    _TabItem(icon: Icons.bookmark_outline, activeIcon: Icons.bookmark, label: 'Saved'),
    _TabItem(icon: Icons.confirmation_number_outlined, activeIcon: Icons.confirmation_number, label: 'Tickets'),
    _TabItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profile'),
  ];

  int _indexFor(BuildContext ctx) {
    final loc = GoRouterState.of(ctx).matchedLocation;
    final idx = _tabs.indexWhere((t) => loc.startsWith(t));
    return idx < 0 ? 0 : idx;
  }

  @override
  Widget build(BuildContext ctx) {
    final idx = _indexFor(ctx);
    return _GlassBar(
      children: List.generate(_items.length, (i) {
        final active = i == idx;
        final item = _items[i];
        return _TabTile(
          icon: active ? item.activeIcon : item.icon,
          label: item.label,
          active: active,
          onTap: () => ctx.go(_tabs[i]),
        );
      }),
    );
  }
}

// ── Volunteer: 4 tabs with elevated Scan ──────────────────────────────────────

class _VolunteerTabBar extends StatelessWidget {
  const _VolunteerTabBar({required this.context});
  final BuildContext context;

  static const _tabs = [
    Routes.volunteerHome,
    Routes.scanner,
    Routes.volunteerTraining,
    Routes.profile,
  ];

  int _indexFor(BuildContext ctx) {
    final loc = GoRouterState.of(ctx).matchedLocation;
    return [
      Routes.volunteerHome,
      Routes.scanner,
      Routes.volunteerTraining,
      Routes.profile,
    ].indexWhere((t) => loc.startsWith(t));
  }

  @override
  Widget build(BuildContext ctx) {
    final idx = _indexFor(ctx);
    final bottomPad = MediaQuery.of(ctx).padding.bottom;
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
            children: [
              _TabTile(icon: idx == 0 ? Icons.event_available : Icons.event_available_outlined, label: 'Shifts', active: idx == 0, onTap: () => ctx.go(Routes.volunteerHome)),
              // Elevated scan button — Transform.translate used instead of negative margin
              GestureDetector(
                onTap: () => ctx.push(Routes.scanner),
                child: Transform.translate(
                  offset: const Offset(0, -10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppColors.coral, AppColors.gold],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.coral.withAlpha(80),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.qr_code_scanner, size: 24, color: Colors.white),
                      ),
                      const SizedBox(height: 3),
                      const Text('Scan', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: AppColors.coral, letterSpacing: 0.2)),
                    ],
                  ),
                ),
              ),
              _TabTile(icon: idx == 2 ? Icons.school : Icons.school_outlined, label: 'Grow', active: idx == 2, onTap: () => ctx.go(Routes.volunteerTraining)),
              _TabTile(icon: idx == 3 ? Icons.person : Icons.person_outline, label: 'Profile', active: idx == 3, onTap: () => ctx.go(Routes.profile)),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Shared glass bar container ─────────────────────────────────────────────────

class _GlassBar extends StatelessWidget {
  const _GlassBar({required this.children});
  final List<Widget> children;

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
            children: children,
          ),
        ),
      ),
    );
  }
}

class _TabTile extends StatelessWidget {
  const _TabTile({required this.icon, required this.label, required this.active, required this.onTap});
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 5,
              height: 5,
              margin: const EdgeInsets.only(bottom: 3),
              decoration: BoxDecoration(
                color: active ? AppColors.coral : Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
            Icon(icon, size: 22, color: active ? AppColors.navy : AppColors.textMuted),
            const SizedBox(height: 3),
            Text(
              label,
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
  }
}

class _TabItem {
  const _TabItem({required this.icon, required this.activeIcon, required this.label});
  final IconData icon;
  final IconData activeIcon;
  final String label;
}
