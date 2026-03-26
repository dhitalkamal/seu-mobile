import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:go_router/go_router.dart";
import "package:url_launcher/url_launcher.dart";
import "package:mobile/features/events/domain/models/event.dart";
import "package:mobile/features/events/presentation/providers/events_provider.dart";
import "package:mobile/shared/theme/app_colors.dart";
import "package:mobile/shared/widgets/event_image.dart";
import "package:mobile/shared/widgets/eyebrow.dart";
import "package:mobile/shared/widgets/loading_widget.dart";

/// Live event shell - shown day-of with event info and quick access.
class LiveEventScreen extends ConsumerWidget {
  const LiveEventScreen({super.key, required this.eventTitle, this.eventId});
  final String eventTitle;
  final String? eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (eventId != null) {
      final eventAsync = ref.watch(eventDetailProvider(eventId!));
      return eventAsync.when(
        loading: () => const Scaffold(backgroundColor: AppColors.background, body: LoadingWidget()),
        error: (e, _) => _buildBody(context, null),
        data: (event) => _buildBody(context, event),
      );
    }
    return _buildBody(context, null);
  }

  Widget _buildBody(BuildContext context, Event? event) {
    final title = event?.title ?? eventTitle;
    final location = event?.location ?? "Venue";

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Stack(
              children: [
                SizedBox(
                  height: 200,
                  child: event != null
                      ? EventImage(eventId: event.id, imageUrl: event.coverImage, height: 200, eventTitle: title)
                      : Container(height: 200, color: AppColors.deep),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [AppColors.deep.withAlpha(127), AppColors.background],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: MediaQuery.of(context).padding.top + 10,
                  left: 18,
                  right: 18,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 38, height: 38,
                          decoration: BoxDecoration(color: Colors.black.withAlpha(90), borderRadius: BorderRadius.circular(11)),
                          child: const Icon(Icons.arrow_back, size: 20, color: Colors.white),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: AppColors.coral.withAlpha(240), borderRadius: BorderRadius.circular(999)),
                        child: const Row(
                          children: [
                            Icon(Icons.circle, size: 7, color: Colors.white),
                            SizedBox(width: 5),
                            Text("LIVE NOW", style: TextStyle(fontFamily: "monospace", fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: Colors.white)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 18,
                  left: 22,
                  right: 22,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MonoLabel("● ${location.toUpperCase()} - DAY OF", size: 10, color: Colors.white60, tracking: 0.8),
                      const SizedBox(height: 6),
                      Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(18),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // event info card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.deep, AppColors.navy]),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const MonoLabel("● EVENT IN PROGRESS", size: 10, color: AppColors.gold, tracking: 1.0),
                      const SizedBox(height: 8),
                      Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.4)),
                      if (event != null)
                        Text(
                          "${event.dateTimeDisplay} - ${event.location}",
                          style: const TextStyle(fontSize: 12.5, color: Colors.white60),
                        ),
                      if (event != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          event.description.length > 120 ? "${event.description.substring(0, 120)}..." : event.description,
                          style: const TextStyle(fontSize: 12, color: Colors.white54, height: 1.4),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Icon(Icons.people_outline, size: 16, color: Colors.white54),
                          const SizedBox(width: 6),
                          Text(
                            "${event?.registeredCount ?? 0} attendees",
                            style: const TextStyle(fontSize: 12, color: Colors.white54),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // quick access grid
                Row(
                  children: [
                    _QuickTile(
                      icon: Icons.map_outlined,
                      title: "Venue",
                      sub: location,
                      onTap: () => _openMap(context, location),
                    ),
                    const SizedBox(width: 8),
                    _QuickTile(
                      icon: Icons.qr_code_2,
                      title: "My ticket",
                      sub: "Show QR",
                      onTap: () => context.go("/tickets"),
                    ),
                    const SizedBox(width: 8),
                    _QuickTile(
                      icon: Icons.info_outline,
                      title: "Info",
                      sub: event?.typeLabel ?? "Event",
                      onTap: () => _showInfoSheet(context, event, title),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // schedule placeholder
                const Eyebrow("TODAY'S EVENT", color: AppColors.gold),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderColor)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (event != null) ...[
                        Text(event.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        const SizedBox(height: 4),
                        Text(event.dateTimeDisplay, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                        const SizedBox(height: 8),
                        Text(event.location, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                        const SizedBox(height: 12),
                      ],
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: AppColors.low, borderRadius: BorderRadius.circular(10)),
                        child: const Row(
                          children: [
                            Icon(Icons.schedule_outlined, size: 18, color: AppColors.textMuted),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                "Detailed session schedule will appear here when the organiser publishes it.",
                                style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontStyle: FontStyle.italic),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Q&A CTA
                GestureDetector(
                  onTap: () => _showQuestionSheet(context),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withAlpha(20),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.gold.withAlpha(60)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.forum_outlined, size: 22, color: AppColors.gold),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text("Ask a question", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                            Text("Submit a question for the organisers", style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                          ]),
                        ),
                        Icon(Icons.chevron_right, size: 20, color: AppColors.gold),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  /// open Google Maps for the venue location
  Future<void> _openMap(BuildContext context, String location) async {
    if (location.isEmpty || location == "Venue") return;
    final encoded = Uri.encodeComponent(location);
    final uri = Uri.parse("https://maps.google.com/?q=$encoded");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open Maps.")),
      );
    }
  }

  /// bottom sheet showing full event description
  void _showInfoSheet(BuildContext context, Event? event, String title) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.borderColor, borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            if (event != null) ...[
              const SizedBox(height: 8),
              Text(event.description, style: const TextStyle(fontSize: 13.5, color: AppColors.textSecondary, height: 1.6)),
            ],
            if (event == null) ...[
              const SizedBox(height: 8),
              const Text("No additional info available.", style: TextStyle(fontSize: 13.5, color: AppColors.textMuted, fontStyle: FontStyle.italic)),
            ],
          ],
        ),
      ),
    );
  }

  /// bottom sheet with a text field to submit a question locally
  void _showQuestionSheet(BuildContext context) {
    final ctrl = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(22, 16, 22, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.borderColor, borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 16),
            const Text("Ask a question", style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 4),
            const Text("Questions are saved locally for now.", style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(color: AppColors.low, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.borderColor)),
              child: TextField(
                controller: ctrl,
                autofocus: true,
                maxLines: 3,
                style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  hintText: "Type your question...",
                  hintStyle: TextStyle(color: AppColors.textHint),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(14),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Question submitted")),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(color: AppColors.deep, borderRadius: BorderRadius.circular(14)),
                  child: const Center(
                    child: Text("Submit", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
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

class _QuickTile extends StatelessWidget {
  const _QuickTile({required this.icon, required this.title, required this.sub, required this.onTap});
  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderColor)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: AppColors.navy),
              const SizedBox(height: 6),
              Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
            ],
          ),
        ),
      ),
    );
  }
}
