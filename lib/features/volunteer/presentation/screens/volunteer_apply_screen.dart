import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/volunteer/data/volunteer_repository.dart';
import 'package:mobile/shared/theme/app_colors.dart';
import 'package:mobile/shared/utils/toast.dart';
import 'package:mobile/shared/widgets/eyebrow.dart';
import 'package:mobile/shared/widgets/primary_button.dart';

/// Volunteer apply screen - submit application for a specific volunteer role.
class VolunteerApplyScreen extends ConsumerStatefulWidget {
  const VolunteerApplyScreen({
    super.key,
    required this.roleId,
    required this.eventId,
  });

  /// The volunteer role ID to apply to.
  final String roleId;

  /// The event this role belongs to.
  final String eventId;

  @override
  ConsumerState<VolunteerApplyScreen> createState() => _VolunteerApplyScreenState();
}

class _VolunteerApplyScreenState extends ConsumerState<VolunteerApplyScreen> {
  final _skills = {
    'Front-of-house': true,
    'Stage management': false,
    'First aid': true,
    'Languages': true,
    'Photography': false,
    'Hospitality': false,
  };

  final _days = {0: false, 1: false, 2: false, 3: true, 4: false, 5: true, 6: true};
  int _timeSlot = 2; // 0=mornings, 1=afternoons, 2=evenings
  bool _loading = false;

  static const _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _timeLabels = ['Mornings', 'Afternoons', 'Evenings'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(color: AppColors.navy),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Eyebrow('BECOME A VOLUNTEER', color: AppColors.coral),
            const SizedBox(height: 10),
            RichText(
              text: const TextSpan(
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w500, color: AppColors.textPrimary, letterSpacing: -0.8, height: 1.1),
                children: [
                  TextSpan(text: 'Help host the rooms '),
                  TextSpan(text: 'you love.', style: TextStyle(fontStyle: FontStyle.italic, color: AppColors.coral, fontFamily: 'serif')),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const SerifItalic('Run check-in, manage stages, support hospitality. Earn certificates and access to private events.', size: 14),
            const SizedBox(height: 20),

            // what you get card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFFFDADA), Color(0xFFFFE9E9)]),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Eyebrow('WHAT YOU GET', color: AppColors.coral),
                  const SizedBox(height: 14),
                  ...[
                    [Icons.workspace_premium_outlined, 'Certificates after 5 modules + 1 shift'],
                    [Icons.theater_comedy_outlined, 'Free patron-tier access to gala events'],
                    [Icons.groups_outlined, 'A real network of 800+ volunteers'],
                  ].map((h) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(children: [
                      Icon(h[0] as IconData, size: 20, color: AppColors.coral),
                      const SizedBox(width: 10),
                      Expanded(child: Text(h[1] as String, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.deep))),
                    ]),
                  )),
                ],
              ),
            ),
            const SizedBox(height: 22),

            const Eyebrow('YOUR SKILLS - PICK ALL THAT APPLY', color: AppColors.textMuted, dot: false),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _skills.entries.map((e) {
                final on = e.value;
                return GestureDetector(
                  onTap: () => setState(() => _skills[e.key] = !on),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: on ? AppColors.deep : AppColors.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: on ? AppColors.deep : AppColors.borderColor, width: on ? 1.5 : 1),
                    ),
                    child: Text(e.key, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: on ? Colors.white : AppColors.textPrimary)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),

            const Eyebrow('AVAILABILITY', color: AppColors.textMuted, dot: false),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderColor)),
              child: Column(
                children: [
                  Row(
                    children: List.generate(7, (i) => Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _days[i] = !(_days[i] ?? false)),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          margin: EdgeInsets.only(right: i < 6 ? 6 : 0),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: _days[i] == true ? AppColors.deep : AppColors.low,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Text(
                            _dayLabels[i],
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _days[i] == true ? Colors.white : AppColors.textMuted),
                          ),
                        ),
                      ),
                    )),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: List.generate(3, (i) => Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _timeSlot = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: i == _timeSlot ? AppColors.deep : AppColors.surface,
                            borderRadius: BorderRadius.circular(9),
                            border: i == _timeSlot ? null : Border.all(color: AppColors.borderColor),
                          ),
                          child: Text(
                            _timeLabels[i],
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: i == _timeSlot ? Colors.white : AppColors.textPrimary),
                          ),
                        ),
                      ),
                    )),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.navy.withAlpha(10), borderRadius: BorderRadius.circular(12)),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, size: 18, color: AppColors.navy),
                  SizedBox(width: 10),
                  Expanded(child: Text('Approvals usually take 24 hours. We\'ll notify you when you can book your first shift.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4))),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(22, 12, 22, MediaQuery.of(context).padding.bottom + 16),
        child: PrimaryButton(
          label: 'Submit application',
          icon: const Icon(Icons.arrow_forward, size: 16, color: Colors.white),
          loading: _loading,
          onPressed: () async {
            setState(() => _loading = true);
            try {
              // collect selected skills and availability before submitting
              final selectedSkills = _skills.entries
                  .where((e) => e.value)
                  .map((e) => e.key)
                  .toList();

              await ref.read(volunteerRepositoryProvider).applyToRole(
                    roleId: widget.roleId,
                    eventId: widget.eventId,
                    skills: selectedSkills,
                    availableDays: Map<int, bool>.from(_days),
                    timeSlot: _timeSlot,
                  );
              if (!context.mounted) return;
              Navigator.pop(context);
              showSuccessToast(context, 'Application submitted! We\'ll notify you within 24 hours.');
            } catch (e) {
              if (context.mounted) showErrorToast(context, e);
            } finally {
              if (mounted) setState(() => _loading = false);
            }
          },
        ),
      ),
    );
  }
}
