import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sansaar_mobile/core/router/app_router.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';
import 'package:sansaar_mobile/shared/widgets/primary_button.dart';

/// Post-event rating — stars, highlight tags, optional note to organisers.
class RateEventScreen extends StatefulWidget {
  const RateEventScreen({super.key, required this.eventTitle});
  final String eventTitle;

  @override
  State<RateEventScreen> createState() => _RateEventScreenState();
}

class _RateEventScreenState extends State<RateEventScreen> {
  int _stars = 4;
  final _selected = <String>{};
  final _noteCtrl = TextEditingController();

  static const _tags = [
    ['Speakers', Icons.record_voice_over_outlined],
    ['Venue', Icons.place_outlined],
    ['Schedule', Icons.schedule_outlined],
    ['Food', Icons.restaurant_outlined],
    ['Networking', Icons.people_outline],
    ['Value', Icons.paid_outlined],
  ];

  static const _labels = ['', 'Poor', 'Fair', 'Good', 'Excellent', 'Outstanding'];

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(color: AppColors.navy),
        actions: [
          TextButton(
            onPressed: () => context.go(Routes.home),
            child: const Text('Skip', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Eyebrow("● THAT'S A WRAP", color: AppColors.success),
            const SizedBox(height: 10),
            RichText(
              text: const TextSpan(
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w500, color: AppColors.textPrimary, letterSpacing: -0.8, height: 1.1),
                children: [
                  TextSpan(text: 'How was the '),
                  TextSpan(text: 'summit?', style: TextStyle(fontStyle: FontStyle.italic, color: AppColors.success, fontFamily: 'serif')),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const SerifItalic('Your honest feedback helps organisers plan better events.', size: 14),
            const SizedBox(height: 22),

            // event card + stars
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.borderColor)),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(width: 64, height: 64, color: AppColors.navy,
                      child: const Icon(Icons.event, color: Colors.white, size: 28)),
                  ),
                  const SizedBox(height: 12),
                  Text(widget.eventTitle, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  const Text('Oct 12 · Attended', style: TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) => GestureDetector(
                      onTap: () => setState(() => _stars = i + 1),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          i < _stars ? Icons.star_rounded : Icons.star_outline_rounded,
                          size: 36,
                          color: i < _stars ? AppColors.gold : AppColors.borderColor,
                        ),
                      ),
                    )),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_labels[_stars]} · $_stars of 5',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.gold, letterSpacing: 0.3),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Eyebrow('WHAT STOOD OUT?', color: AppColors.textMuted, dot: false),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _tags.map((t) {
                final on = _selected.contains(t[0]);
                return GestureDetector(
                  onTap: () => setState(() => on ? _selected.remove(t[0]) : _selected.add(t[0] as String)),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: on ? AppColors.deep : AppColors.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: on ? AppColors.deep : AppColors.borderColor, width: on ? 1.5 : 1),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(t[1] as IconData, size: 14, color: on ? Colors.white : AppColors.textMuted),
                      const SizedBox(width: 6),
                      Text(t[0] as String, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: on ? Colors.white : AppColors.textPrimary)),
                    ]),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            const Eyebrow('NOTE TO ORGANISERS · OPTIONAL', color: AppColors.textMuted, dot: false),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.borderColor)),
              child: TextField(
                controller: _noteCtrl,
                maxLines: 4,
                style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Share your thoughts with the organiser…',
                  hintStyle: TextStyle(color: AppColors.textHint, fontSize: 13),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(14),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(22, 12, 22, MediaQuery.of(context).padding.bottom + 16),
        child: PrimaryButton(
          label: 'Submit review',
          icon: const Icon(Icons.send_outlined, size: 16, color: Colors.white),
          onPressed: () => context.go(Routes.home),
        ),
      ),
    );
  }
}
