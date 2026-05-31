import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/features/events/domain/models/event.dart';
import 'package:mobile/features/events/presentation/providers/events_provider.dart';
import 'package:mobile/features/registration/data/registration_repository.dart';
import 'package:mobile/shared/theme/app_colors.dart';
import 'package:mobile/shared/widgets/app_error_widget.dart';
import 'package:mobile/shared/widgets/event_image.dart';
import 'package:mobile/shared/widgets/eyebrow.dart';
import 'package:mobile/shared/widgets/event_map.dart';
import 'package:mobile/shared/widgets/loading_widget.dart';

class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventAsync = ref.watch(eventDetailProvider(eventId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: eventAsync.when(
        loading: () => const Scaffold(body: LoadingWidget()),
        error: (e, _) => Scaffold(
          appBar: AppBar(title: const Text('Event')),
          body: AppErrorWidget(error: e),
        ),
        data: (event) {
          final dateStr = DateFormat('EEEE, MMMM d, y').format(event.startDate);
          final startTime = DateFormat('h:mm a').format(event.startDate);
          final endTime = DateFormat('h:mm a').format(event.endDate);

          return CustomScrollView(
            slivers: [
              // photo hero
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                backgroundColor: AppColors.deep,
                foregroundColor: Colors.white,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      EventImage(
                        eventId: event.id,
                        imageUrl: event.coverImage,
                        fit: BoxFit.cover,
                        eventTitle: event.title,
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0.3, 1.0],
                            colors: [Colors.transparent, Color(0xDD050A26)],
                          ),
                        ),
                      ),
                      // title in the hero
                      Positioned(
                        left: 22,
                        right: 22,
                        bottom: 22,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Eyebrow(
                              '${event.dateDisplay} - ${event.typeLabel}',
                              color: AppColors.coral,
                              dot: false,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              event.title,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: -0.5,
                                height: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // quick info chips
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          SeuPill(
                            event.priceDisplay,
                            bg: event.isFree ? AppColors.mint : AppColors.peach,
                            color: event.isFree ? const Color(0xFF166534) : const Color(0xFF92400E),
                          ),
                          SeuPill(
                            event.isAtCapacity ? 'Sold out' : '${event.spotsLeft} spots left',
                            bg: event.isAtCapacity ? AppColors.softCoral : AppColors.low,
                            color: event.isAtCapacity ? AppColors.coral : AppColors.textSecondary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),

                      // info rows including tappable organizer link
                      _InfoCard(children: [
                        _InfoRow(icon: Icons.calendar_today_outlined, label: 'Date', value: dateStr),
                        _InfoRow(
                          icon: Icons.schedule_outlined,
                          label: 'Time',
                          value: '$startTime to $endTime',
                        ),
                        _InfoRow(icon: Icons.place_outlined, label: 'Location', value: event.location),
                        _InfoRow(
                          icon: Icons.people_outline,
                          label: 'Capacity',
                          value: '${event.registeredCount} / ${event.capacity} registered',
                        ),
                        // tapping organizer row opens the institution screen
                        _OrganizerRow(event: event),
                      ]),
                      const SizedBox(height: 22),

                      // map - only shown when the event has pinned coordinates
                      if (event.latitude != null && event.longitude != null) ...[
                        const Eyebrow('LOCATION MAP', color: AppColors.textMuted, dot: false),
                        const SizedBox(height: 10),
                        EventMap(
                          latitude: event.latitude!,
                          longitude: event.longitude!,
                          title: event.title,
                        ),
                        const SizedBox(height: 22),
                      ],

                      // about section
                      const Eyebrow('ABOUT THIS EVENT', color: AppColors.textMuted, dot: false),
                      const SizedBox(height: 10),
                      Text(
                        event.description,
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.textSecondary,
                          height: 1.65,
                        ),
                      ),
                      const SizedBox(height: 40),

                      // register CTA
                      _RegisterButton(event: event),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        children: List.generate(children.length, (i) => Column(
          children: [
            children[i],
            if (i < children.length - 1)
              const Divider(height: 1, color: AppColors.borderColor),
          ],
        )),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.deep),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MonoLabel(label.toUpperCase(), size: 9.5, color: AppColors.textMuted),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tappable organizer row that navigates to the institution screen.
class _OrganizerRow extends StatelessWidget {
  const _OrganizerRow({required this.event});
  final Event event;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(
        Routes.institutionRoute(
          name: event.title,
          organizerId: event.organizerId,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.business_outlined, size: 18, color: AppColors.deep),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MonoLabel('ORGANISER', size: 9.5, color: AppColors.textMuted),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'View organizer',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.navy,
                          ),
                        ),
                      ),
                      const Icon(Icons.chevron_right, size: 16, color: AppColors.navy),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RegisterButton extends ConsumerStatefulWidget {
  const _RegisterButton({required this.event});
  final Event event;

  @override
  ConsumerState<_RegisterButton> createState() => _RegisterButtonState();
}

class _RegisterButtonState extends ConsumerState<_RegisterButton> {
  bool _loading = false;

  /// Free events: register via API, then navigate to tickets.
  Future<void> _registerFree() async {
    setState(() => _loading = true);
    try {
      final repo = ref.read(
          Provider((r) => RegistrationRepository(r.read(apiClientProvider))));
      final result = await repo.register(eventId: widget.event.id);
      if (!mounted) return;
      final isWaitlist = result['waitlisted'] == true;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(isWaitlist
            ? 'Added to waitlist - position ${result['position']}'
            : 'Registered! Check My Tickets for your QR code.'),
      ));
      if (!isWaitlist) {
        context.go(Routes.tickets);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Paid events: push to cart/checkout flow.
  void _goToCart() {
    context.push('/checkout/cart?eventId=${widget.event.id}&title=${Uri.encodeComponent(widget.event.title)}');
  }

  @override
  Widget build(BuildContext context) {
    final sold = widget.event.isAtCapacity;
    return GestureDetector(
      onTap: sold ? null : (widget.event.isFree ? _registerFree : _goToCart),
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: sold
              ? null
              : const LinearGradient(
                  colors: [AppColors.deep, Color(0xFF1A2A5E)],
                ),
          color: sold ? AppColors.high : null,
          borderRadius: BorderRadius.circular(14),
          boxShadow: sold
              ? null
              : [BoxShadow(color: AppColors.deep.withAlpha(60), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!sold) ...[
              const Icon(Icons.confirmation_number_outlined, size: 18, color: Colors.white),
              const SizedBox(width: 8),
            ],
            Text(
              sold ? 'Sold out' : _loading ? 'Registering...' : 'Register - ${widget.event.priceDisplay}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: sold ? AppColors.textMuted : Colors.white,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
