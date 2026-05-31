import 'package:flutter/material.dart';
import 'package:mobile/shared/theme/app_colors.dart';
import 'package:mobile/shared/widgets/eyebrow.dart';

/// Training guide for volunteers.
/// Static content covering the four core operational areas.
class VolunteerTrainingScreen extends StatelessWidget {
  const VolunteerTrainingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 100),
          children: [
            const Eyebrow('VOLUNTEER', color: AppColors.coral),
            const SizedBox(height: 6),
            const Display('Training guide', size: 26),
            const SizedBox(height: 6),
            const Text(
              'Expand each module to review procedures before your shift.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),

            ..._modules.map(
              (m) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _TrainingModule(module: m),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _modules = [
    _Module(
      icon: Icons.qr_code_scanner_outlined,
      title: 'Check-in procedures',
      subtitle: 'How to scan QR codes and process attendees',
      steps: [
        'Open the Sansaar volunteer scanner from the dashboard.',
        'Ask the attendee to display their ticket QR code.',
        'Hold the phone steady 15-30 cm from the code until it locks.',
        'A green checkmark means the attendee is valid and checked in.',
        'A red X means the code is invalid, already used, or cancelled - escalate to your coordinator.',
        'If the app is offline, the last cached registration list is used for verification.',
        'Log any manual overrides in the issues log at the registration desk.',
      ],
    ),
    _Module(
      icon: Icons.people_outline,
      title: 'Attendee management',
      subtitle: 'Handling issues and escalating problems',
      steps: [
        'Stay calm and professional at all times - you represent the event.',
        'Lost ticket: ask for a photo ID and look up the attendee by name in the volunteer portal.',
        'Access issue: do not grant entry without confirmation from a coordinator.',
        'Complaints: listen, acknowledge, and direct to the organizer table.',
        'Capacity issues: immediately radio your zone coordinator before turning anyone away.',
        'Medical concern: call the on-site first-aid team via radio channel 3.',
        'Disturbance: do not physically intervene - call security via radio channel 1.',
      ],
    ),
    _Module(
      icon: Icons.health_and_safety_outlined,
      title: 'Emergency protocols',
      subtitle: 'Safety guidelines and evacuation procedures',
      steps: [
        'Know all four emergency exits before your shift starts.',
        'Fire alarm: guide attendees to the nearest exit calmly, do not use lifts.',
        'Medical emergency: call 999 first, then radio first-aid on channel 3.',
        'Evacuation assembly point is marked on the venue map in your briefing pack.',
        'Do not re-enter the venue until the all-clear from event management.',
        'Account for your zone attendees at the assembly point and report to your coordinator.',
        'Never leave your post during an emergency unless directed by event management.',
      ],
    ),
    _Module(
      icon: Icons.forum_outlined,
      title: 'Communication',
      subtitle: 'Coordinator contacts and radio procedures',
      steps: [
        'Your radio is your primary tool - keep it charged and audible at all times.',
        'Channel 1: security. Channel 2: event management. Channel 3: first aid.',
        'Speak clearly: state your name, zone, and issue before giving details.',
        'WhatsApp backup group is pinned in your volunteer briefing message.',
        'Escalate anything you cannot resolve in 2 minutes to your zone coordinator.',
        'End of shift: debrief with your coordinator before leaving - report any incidents.',
        'If your radio fails, find the nearest event staff wearing a hi-vis vest.',
      ],
    ),
  ];
}

class _Module {
  const _Module({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.steps,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<String> steps;
}

class _TrainingModule extends StatefulWidget {
  const _TrainingModule({required this.module});
  final _Module module;

  @override
  State<_TrainingModule> createState() => _TrainingModuleState();
}

class _TrainingModuleState extends State<_TrainingModule> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final m = widget.module;
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _expanded ? AppColors.coral : AppColors.borderColor,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // header row
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _expanded ? AppColors.coral.withAlpha(24) : AppColors.low,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      m.icon,
                      size: 22,
                      color: _expanded ? AppColors.coral : AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          m.subtitle,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    size: 20,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),

            // expandable content
            if (_expanded) ...[
              Divider(
                color: AppColors.borderColor,
                height: 1,
                indent: 16,
                endIndent: 16,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: m.steps.asMap().entries.map((entry) {
                    final i = entry.key;
                    final step = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            margin: const EdgeInsets.only(top: 1, right: 10),
                            decoration: BoxDecoration(
                              color: AppColors.coral.withAlpha(20),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${i + 1}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.coral,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              step,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textPrimary,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
