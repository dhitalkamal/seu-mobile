import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';

/// Institution profile — photo header, logo, stats, upcoming events.
class InstitutionScreen extends StatelessWidget {
  const InstitutionScreen({super.key, this.name = 'Albright Institute'});
  final String name;

  static const _heroUrl = 'https://images.unsplash.com/photo-1568910748155-01ca989dbdd6?w=800&q=80';
  static const _events = [
    ['Quantum Computing Summit', 'OCT 12', 'SUMMIT', '1,240 registered'],
    ['Sustainability Ethics Gala', 'OCT 26', 'GALA', '890 registered'],
    ['Patron Symposium', 'NOV 22', 'PRIVATE', '240 registered'],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Stack(
              children: [
                // hero image
                SizedBox(
                  height: 240,
                  child: CachedNetworkImage(imageUrl: _heroUrl, fit: BoxFit.cover, width: double.infinity),
                ),
                // gradient overlay
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.0, 1.0],
                        colors: [Color(0x66000518), Color(0xF2F4F5F7)],
                      ),
                    ),
                  ),
                ),
                // nav buttons
                Positioned(
                  top: MediaQuery.of(context).padding.top + 10,
                  left: 18,
                  right: 18,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _BlurBtn(icon: Icons.arrow_back, onTap: () => Navigator.pop(context)),
                      _BlurBtn(icon: Icons.share_outlined, onTap: () {}),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Transform.translate(
                    offset: const Offset(0, -42),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // logo
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(color: Colors.black.withAlpha(30), blurRadius: 24, offset: const Offset(0, 8))],
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(17),
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(colors: [AppColors.deep, AppColors.navy]),
                              ),
                              child: const Center(
                                child: Text('A', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -1)),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Display('Albright Institute', size: 24),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Icon(Icons.verified_outlined, size: 14, color: AppColors.navy),
                                      const SizedBox(width: 4),
                                      const Text('Verified  ·  London  ·  Est. 1894', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(color: AppColors.deep, borderRadius: BorderRadius.circular(12)),
                              child: const Row(
                                children: [
                                  Icon(Icons.check, size: 15, color: Colors.white),
                                  SizedBox(width: 6),
                                  Text('Following', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const SerifItalic(
                          'Independent research institute on technology, ethics and policy. Hosts the annual Quantum Summit and the Patron Symposium.',
                          size: 15,
                        ),
                        const SizedBox(height: 18),

                        // stats
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.borderColor),
                          ),
                          child: Row(
                            children: [
                              _Stat(value: '42', label: 'Events / year'),
                              Container(width: 1, height: 36, color: AppColors.borderColor),
                              _Stat(value: '12k', label: 'Members'),
                              Container(width: 1, height: 36, color: AppColors.borderColor),
                              _Stat(value: '4.9★', label: 'Avg rating'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // upcoming events
                        const Eyebrow('UPCOMING · 3', color: AppColors.coral),
                        const SizedBox(height: 12),
                        ..._events.map((e) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _EventRow(title: e[0], date: e[1], tag: e[2], count: e[3]),
                        )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlurBtn extends StatelessWidget {
  const _BlurBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(90),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, size: 20, color: Colors.white),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.5, color: AppColors.textPrimary)),
          const SizedBox(height: 3),
          Text(label.toUpperCase(), style: const TextStyle(fontSize: 9.5, color: AppColors.textMuted, letterSpacing: 0.4, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.title, required this.date, required this.tag, required this.count});
  final String title, date, tag, count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: CachedNetworkImage(
              imageUrl: 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=200&q=60',
              width: 64, height: 64, fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Eyebrow('● $date · $tag', color: AppColors.coral, dot: false),
                const SizedBox(height: 4),
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary, letterSpacing: -0.2)),
                const SizedBox(height: 3),
                Text(count, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
        ],
      ),
    );
  }
}
