import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/mode/app_mode_provider.dart';
import 'package:mobile/core/push/fcm_service.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/shared/theme/app_colors.dart';
import 'package:mobile/shared/widgets/eyebrow.dart';
import 'package:mobile/shared/widgets/primary_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 4-step onboarding: Welcome → Role pick → Interests → Notification permission.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0; // 0=welcome, 1=role, 2=interests, 3=notif
  AppMode _role = AppMode.attendee;

  final _interests = {
    'Sustainability': false,
    'Quantum & Tech': true,
    'Architecture': false,
    'Public Policy': true,
    'Climate': true,
    'Fine Art': false,
    'Health & Medicine': false,
    'Music & Performance': true,
    'Literature': false,
    'Cinema': false,
  };

  void _next() {
    if (_step == 2) {
      // fire-and-forget: persist interests before advancing; no need to block UI
      _saveInterests();
    }
    if (_step < 3) {
      setState(() => _step++);
    } else {
      _finish();
    }
  }

  /// Saves selected interest keys to SharedPreferences for later event filtering.
  Future<void> _saveInterests() async {
    final selected = _interests.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList("onboarding_interests", selected);
  }

  void _finish() {
    ref.read(appModeProvider.notifier).setMode(_role);
    context.go(_role == AppMode.volunteer ? Routes.volunteerHome : Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _buildStep(),
        ),
      ),
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return _WelcomePage(key: const ValueKey(0), onNext: _next, onSkip: () => setState(() => _step = 1));
      case 1:
        return _RolePickPage(
          key: const ValueKey(1),
          selected: _role,
          onSelect: (r) => setState(() => _role = r),
          onNext: _next,
        );
      case 2:
        return _InterestsPage(
          key: const ValueKey(2),
          interests: _interests,
          onToggle: (k) => setState(() => _interests[k] = !_interests[k]!),
          onNext: _next,
        );
      case 3:
        return _NotifPermPage(key: const ValueKey(3), onAllow: _finish, onSkip: _finish);
      default:
        return const SizedBox.shrink();
    }
  }
}

// Step 0: Welcome carousel

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({super.key, required this.onNext, required this.onSkip});
  final VoidCallback onNext;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const MonoLabel('2 OF 3', size: 12, color: AppColors.textMuted),
              GestureDetector(
                onTap: onSkip,
                child: const Text('Skip', style: TextStyle(fontSize: 13, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // card
          Container(
            height: 340,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Eyebrow('● A SEAT AT EVERY TABLE', color: AppColors.deep),
                const Spacer(),
                ...['Quantum Computing Summit', 'Sustainability Ethics Gala', 'Modern Urban Design Lab'].asMap().entries.map((e) {
                  final offsets = [-1.2, 0.8, -0.4];
                  return Transform.rotate(
                    angle: offsets[e.key] * 3.14159 / 180,
                    child: Container(
                      margin: EdgeInsets.only(left: e.key * 12.0, bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black.withAlpha(15), blurRadius: 16, offset: const Offset(0, 6))],
                      ),
                      child: Text(e.value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary)),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Display('Discover events\nthat shape ideas.', size: 30),
          const SizedBox(height: 12),
          const SerifItalic('From institutions you care about, curated for you.', size: 15),
          const Spacer(),
          PrimaryButton(label: 'Continue', onPressed: onNext),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// Step 1: Role pick

class _RolePickPage extends StatelessWidget {
  const _RolePickPage({super.key, required this.selected, required this.onSelect, required this.onNext});
  final AppMode selected;
  final void Function(AppMode) onSelect;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Eyebrow('● HOW WILL YOU JOIN?', color: AppColors.coral),
          const SizedBox(height: 10),
          const Display('Pick your side\nof the room.', size: 30),
          const SizedBox(height: 8),
          const SerifItalic('You can switch later from Profile. Most members hold both roles.', size: 14),
          const SizedBox(height: 24),

          _RoleCard(
            icon: Icons.local_activity_outlined,
            iconBg: AppColors.lavender,
            title: "I'm an Attendee",
            description: 'Discover events, register, pay, and show your QR ticket at the door.',
            chips: const ['Discover', 'Ticket', 'Save'],
            selected: selected == AppMode.attendee,
            onTap: () => onSelect(AppMode.attendee),
          ),
          const SizedBox(height: 12),
          _RoleCard(
            icon: Icons.volunteer_activism_outlined,
            iconBg: AppColors.softCoral,
            title: "I'm a Volunteer",
            description: 'Run check-in, manage shifts, complete training, earn certificates.',
            chips: const ['Scan', 'Shifts', 'Certify'],
            selected: selected == AppMode.volunteer,
            onTap: () => onSelect(AppMode.volunteer),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.borderColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.info_outline, size: 14, color: AppColors.textMuted),
                SizedBox(width: 6),
                Text('Both roles can be added later', style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          const Spacer(),
          PrimaryButton(
            label: selected == AppMode.volunteer ? 'Continue as Volunteer' : 'Continue as Attendee',
            onPressed: onNext,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({required this.icon, required this.iconBg, required this.title, required this.description, required this.chips, required this.selected, required this.onTap});
  final IconData icon;
  final Color iconBg;
  final String title;
  final String description;
  final List<String> chips;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? AppColors.deep : AppColors.borderColor, width: selected ? 2 : 1),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
                  child: Icon(icon, size: 24, color: AppColors.deep),
                ),
                const SizedBox(height: 12),
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.3, color: AppColors.textPrimary)),
                const SizedBox(height: 6),
                Text(description, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
                const SizedBox(height: 12),
                Row(
                  children: chips.map((c) => Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Text(c, style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
                  )).toList(),
                ),
              ],
            ),
            if (selected)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(color: AppColors.deep, shape: BoxShape.circle),
                  child: const Icon(Icons.check, size: 16, color: Colors.white),
                ),
              )
            else
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.borderColor, width: 2)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Step 2: Interests

class _InterestsPage extends StatelessWidget {
  const _InterestsPage({super.key, required this.interests, required this.onToggle, required this.onNext});
  final Map<String, bool> interests;
  final void Function(String) onToggle;
  final VoidCallback onNext;

  int get _count => interests.values.where((v) => v).length;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Eyebrow('● STEP 2 OF 3 · PERSONALIZE', color: AppColors.gold),
          const SizedBox(height: 10),
          const Display('Pick what excites you.', size: 28),
          const SizedBox(height: 8),
          const SerifItalic('We\'ll curate your home feed around these. Pick at least three.', size: 14),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Selected', style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                Text.rich(
                  TextSpan(
                    text: '$_count',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                    children: const [
                      TextSpan(text: ' / min 3', style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w400)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: interests.entries.map((e) {
                  final on = e.value;
                  return GestureDetector(
                    onTap: () => onToggle(e.key),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: on ? AppColors.deep : AppColors.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: on ? AppColors.deep : AppColors.borderColor, width: on ? 1.5 : 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(e.key, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: on ? Colors.white : AppColors.textPrimary)),
                          if (on) ...[const SizedBox(width: 6), const Icon(Icons.check, size: 14, color: Colors.white)],
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Continue',
            onPressed: _count >= 3 ? onNext : null,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// Step 3: Notification permission

class _NotifPermPage extends StatelessWidget {
  const _NotifPermPage({super.key, required this.onAllow, required this.onSkip});
  final VoidCallback onAllow;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Eyebrow("● STEP 3 OF 3", color: AppColors.gold),
          const SizedBox(height: 10),
          const Display("Don't miss your doors.", size: 28),
          const SizedBox(height: 8),
          const SerifItalic('Get a nudge 24h and 1h before each event you\'ve registered for.', size: 14),
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Container(height: 4, decoration: const BoxDecoration(gradient: LinearGradient(colors: [AppColors.coral, AppColors.gold]))),
                ...[
                  [Icons.campaign_outlined, 'Event reminders', '24h and 1h before doors'],
                  [Icons.confirmation_number_outlined, 'Ticket activity', 'Confirmations, refunds, waitlist'],
                  [Icons.favorite_border, 'Followed institutions', 'New events from places you follow'],
                  [Icons.volunteer_activism_outlined, 'Shift updates', 'Coordinator messages, cancellations'],
                ].asMap().entries.map((e) {
                  final item = e.value;
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                    decoration: BoxDecoration(
                      border: e.key > 0 ? const Border(top: BorderSide(color: AppColors.borderColor)) : null,
                    ),
                    child: Row(
                      children: [
                        Icon(item[0] as IconData, size: 20, color: AppColors.deep),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item[1] as String, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                              Text(item[2] as String, style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted, height: 1.4)),
                            ],
                          ),
                        ),
                        // toggle pill (on state)
                        Container(
                          width: 34,
                          height: 20,
                          decoration: BoxDecoration(color: AppColors.deep, borderRadius: BorderRadius.circular(999)),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Container(
                              width: 16,
                              height: 16,
                              margin: const EdgeInsets.only(right: 2),
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.gold.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: const [
                Icon(Icons.shield_outlined, size: 18, color: AppColors.gold),
                SizedBox(width: 10),
                Expanded(
                  child: Text('You can change this anytime in Profile → Notifications.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
                ),
              ],
            ),
          ),
          const Spacer(),
          PrimaryButton(
            label: 'Allow notifications',
            onPressed: () async {
              await FcmService.instance.requestPermission();
              onAllow();
            },
          ),
          const SizedBox(height: 14),
          Center(
            child: GestureDetector(
              onTap: onSkip,
              child: const Text('Maybe later', style: TextStyle(fontSize: 13, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
