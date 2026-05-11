import "dart:async";
import "dart:convert";
import "dart:io";
import "dart:ui";

import "package:flutter/material.dart";
import "package:flutter/rendering.dart";
import "package:flutter/services.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:qr_flutter/qr_flutter.dart";
import "package:url_launcher/url_launcher.dart";
import "package:mobile/core/error/api_exception.dart";
import "package:mobile/features/auth/presentation/providers/auth_provider.dart";
import "package:mobile/features/registration/data/registration_repository.dart";
import "package:mobile/features/registration/domain/models/wallet_pass.dart";
import "package:mobile/features/registration/presentation/providers/registration_provider.dart";
import "package:mobile/features/tickets/domain/models/ticket.dart";
import "package:mobile/features/tickets/presentation/providers/tickets_provider.dart";
import "package:mobile/shared/theme/app_colors.dart";
import "package:mobile/shared/widgets/app_error_widget.dart";
import "package:mobile/shared/widgets/eyebrow.dart";
import "package:mobile/shared/widgets/loading_widget.dart";

class TicketsScreen extends ConsumerStatefulWidget {
  const TicketsScreen({super.key});

  @override
  ConsumerState<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends ConsumerState<TicketsScreen> {
  Timer? _retryTimer;

  /// 0 = upcoming, 1 = past, 2 = waitlist
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    // poll every 30 seconds while offline so we reconnect automatically
    _retryTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (ref.read(isOfflineModeProvider)) {
        ref.invalidate(myRegistrationsProvider);
      }
    });
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    super.dispose();
  }

  /// upcoming: registered status with a future date, or confirmed/pending
  List<Ticket> _upcoming(List<Ticket> tickets) {
    final now = DateTime.now();
    return tickets.where((t) {
      final isUpcomingStatus = t.status == "confirmed" ||
          t.status == "pending" ||
          t.status == "registered";
      // if we have a parsed event date, require it to be in the future
      try {
        final date = DateTime.parse(t.eventDate);
        return isUpcomingStatus && date.isAfter(now);
      } catch (_) {
        return isUpcomingStatus;
      }
    }).toList();
  }

  /// past: date is in the past, or checked_in status
  List<Ticket> _past(List<Ticket> tickets) {
    final now = DateTime.now();
    return tickets.where((t) {
      if (t.status == "checked_in" || t.status == "cancelled") return true;
      try {
        final date = DateTime.parse(t.eventDate);
        return date.isBefore(now);
      } catch (_) {
        return false;
      }
    }).toList();
  }

  /// waitlist: status is waitlisted
  List<Ticket> _waitlisted(List<Ticket> tickets) =>
      tickets.where((t) => t.status == "waitlisted").toList();

  @override
  Widget build(BuildContext context) {
    final isOffline = ref.watch(isOfflineModeProvider);
    final ticketsAsync = ref.watch(ticketsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ticketsAsync.when(
          loading: () => const LoadingWidget(),
          error: (e, _) => AppErrorWidget(
            error: e,
            onRetry: () => ref.invalidate(ticketsProvider),
          ),
          data: (tickets) {
            final upcoming = _upcoming(tickets);
            final past = _past(tickets);
            final waitlisted = _waitlisted(tickets);

            // pick the active list based on selected tab
            final List<Ticket> shown = switch (_selectedTab) {
              0 => upcoming,
              1 => past,
              2 => waitlisted,
              _ => upcoming,
            };

            return CustomScrollView(
              slivers: [
                // offline mode banner
                if (isOffline)
                  SliverToBoxAdapter(
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF92400E),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.wifi_off, size: 16, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            "Offline mode - showing cached tickets",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        const Expanded(child: Display("My tickets", size: 28)),
                        MonoLabel(
                          "${upcoming.length} UPCOMING",
                          color: AppColors.textMuted,
                          size: 11,
                        ),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(22, 4, 22, 0),
                    child: Text(
                      "Tap any ticket to show the QR full screen.",
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textMuted,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.low,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          _TabChip(
                            label: "Upcoming - ${upcoming.length}",
                            active: _selectedTab == 0,
                            onTap: () => setState(() => _selectedTab = 0),
                          ),
                          _TabChip(
                            label: "Past - ${past.length}",
                            active: _selectedTab == 1,
                            onTap: () => setState(() => _selectedTab = 1),
                          ),
                          _TabChip(
                            label: "Waitlist - ${waitlisted.length}",
                            active: _selectedTab == 2,
                            onTap: () => setState(() => _selectedTab = 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (shown.isEmpty)
                  const SliverFillRemaining(
                    child: Center(
                      child: Text(
                        "No tickets here.\nRegister for an event to see it here.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textMuted,
                          height: 1.6,
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _TicketCard(
                            ticket: shown[i],
                            featured: i == 0 && _selectedTab == 0,
                          ),
                        ),
                        childCount: shown.length,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({required this.label, required this.active, this.onTap});
  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: Colors.black.withAlpha(20),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w600,
              color: active ? AppColors.textPrimary : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _TicketCard extends ConsumerWidget {
  const _TicketCard({required this.ticket, this.featured = false});
  final Ticket ticket;
  final bool featured;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => _showFullQr(context, ref),
      child: Container(
        decoration: BoxDecoration(
          color: featured ? AppColors.deep : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: featured ? null : Border.all(color: AppColors.borderColor),
          boxShadow: featured
              ? [
                  BoxShadow(
                    color: AppColors.deep.withAlpha(46),
                    blurRadius: 36,
                    offset: const Offset(0, 16),
                  ),
                ]
              : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            if (featured)
              Container(
                height: 4,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.coral, AppColors.gold],
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: QrImageView(
                      data: ticket.id,
                      version: QrVersions.auto,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: AppColors.deep,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: AppColors.deep,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Eyebrow(
                              "● ${ticket.eventDate}",
                              color: featured
                                  ? AppColors.gold
                                  : AppColors.coral,
                              dot: false,
                            ),
                            if (featured) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(28),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  ticket.countdown,
                                  style: const TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                    color: AppColors.gold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ticket.eventTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: featured
                                ? Colors.white
                                : AppColors.textPrimary,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          ticket.eventLocation,
                          style: TextStyle(
                            fontSize: 11,
                            color: featured
                                ? Colors.white60
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.qr_code_2,
                    size: 22,
                    color: featured ? Colors.white : AppColors.deep,
                  ),
                ],
              ),
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Divider(
                    color: featured ? Colors.white24 : AppColors.borderColor,
                    height: 1,
                  ),
                ),
                Positioned(
                  left: -8,
                  top: -8,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  right: -8,
                  top: -8,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            Container(
              color: featured ? Colors.white.withAlpha(10) : AppColors.low,
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ticket.code,
                          style: TextStyle(
                            fontFamily: "monospace",
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.5,
                            color: featured
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Tap to present",
                          style: TextStyle(
                            fontSize: 10,
                            color: featured
                                ? Colors.white54
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: featured ? Colors.white38 : AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFullQr(BuildContext context, WidgetRef ref) {
    final user = ref.read(authProvider).valueOrNull;
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => _QrFullScreen(
          ticket: ticket,
          userName: user?.fullName ?? "Attendee",
        ),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }
}

class _QrFullScreen extends ConsumerStatefulWidget {
  const _QrFullScreen({required this.ticket, required this.userName});
  final Ticket ticket;
  final String userName;

  @override
  ConsumerState<_QrFullScreen> createState() => _QrFullScreenState();
}

class _QrFullScreenState extends ConsumerState<_QrFullScreen> {
  bool _appleLoading = false;
  bool _googleLoading = false;
  bool _pdfLoading = false;

  /// download the PDF ticket and save it to the device's temp directory,
  /// then open it via url_launcher so the OS handles it (share sheet / viewer)
  Future<void> _downloadPdf() async {
    setState(() => _pdfLoading = true);
    try {
      final bytes = await ref
          .read(registrationRepositoryProvider)
          .downloadTicketPdf(widget.ticket.registration.id);

      // write to a predictable temp path
      final tmpDir = Directory.systemTemp;
      final file = File(
        '${tmpDir.path}/ticket_${widget.ticket.registration.id}.pdf',
      );
      await file.writeAsBytes(bytes);

      final uri = Uri.file(file.path);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("PDF saved to ${file.path}"),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: AppColors.coral,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Could not download PDF: $e"),
            backgroundColor: AppColors.coral,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _pdfLoading = false);
    }
  }

  Future<void> _fetchPass(String passType) async {
    setState(() {
      if (passType == "apple") {
        _appleLoading = true;
      } else {
        _googleLoading = true;
      }
    });
    try {
      final pass = await ref
          .read(registrationRepositoryProvider)
          .getWalletPass(
            registrationId: widget.ticket.registration.id,
            passType: passType,
          );
      if (mounted) _showPassDialog(pass);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppColors.coral),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          if (passType == "apple") {
            _appleLoading = false;
          } else {
            _googleLoading = false;
          }
        });
      }
    }
  }

  void _showPassDialog(WalletPass pass) {
    showDialog<void>(
      context: context,
      builder: (_) => _DigitalPassDialog(pass: pass, ticket: widget.ticket),
    );
  }

  /// open Google Maps with a query for the event location
  Future<void> _openMap() async {
    final location = widget.ticket.eventLocation;
    if (location.isEmpty) return;
    final encoded = Uri.encodeComponent(location);
    final uri = Uri.parse("https://maps.google.com/?q=$encoded");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open Maps.")),
      );
    }
  }

  /// copy a shareable link to clipboard and show toast
  Future<void> _share() async {
    final text = "Check out ${widget.ticket.eventTitle} - ${widget.ticket.eventLocation}";
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Link copied")),
      );
    }
  }

  /// open device calendar via URL scheme - falls back to toast on failure
  Future<void> _openCalendar() async {
    // use a webcal/data URI that opens the system calendar chooser
    final uri = Uri.parse("calshow:");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      // Android fallback - open Google Calendar
      final gcal = Uri.parse("https://calendar.google.com/calendar/r");
      if (await canLaunchUrl(gcal)) {
        await launchUrl(gcal, mode: LaunchMode.externalApplication);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not open calendar.")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticket = widget.ticket;
    final userName = widget.userName;
    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(20),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const Spacer(),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(20),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.circle,
                              size: 7,
                              color: Colors.greenAccent,
                            ),
                            SizedBox(width: 5),
                            Text(
                              "BRIGHTNESS MAX",
                              style: TextStyle(
                                fontFamily: "monospace",
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: _share,
                    child: const Icon(Icons.ios_share, size: 22, color: Colors.white60),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(100),
                            blurRadius: 60,
                            offset: const Offset(0, 24),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            height: 5,
                            margin: const EdgeInsets.only(bottom: 18),
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [AppColors.coral, AppColors.gold],
                              ),
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(24),
                              ),
                            ),
                          ),
                          MonoLabel(
                            "● ${ticket.eventLocation.toUpperCase()}",
                            size: 9.5,
                            color: AppColors.textMuted,
                            tracking: 1.0,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            ticket.eventTitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.event_outlined,
                                size: 13,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                ticket.eventDateTime,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(width: 14),
                              const Icon(
                                Icons.place_outlined,
                                size: 13,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  ticket.eventLocation,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Container(
                            width: 210,
                            height: 210,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(
                                color: AppColors.deep,
                                width: 2.5,
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: QrImageView(
                              data: ticket.code,
                              version: QrVersions.auto,
                              eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: AppColors.deep,
                              ),
                              dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: AppColors.deep,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            ticket.code.replaceAll("-", " - "),
                            style: const TextStyle(
                              fontFamily: "monospace",
                              fontWeight: FontWeight.w700,
                              letterSpacing: 3.5,
                              fontSize: 18,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            "${ticket.registration.quantity} attendee - General admission",
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.low,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.badge_outlined,
                                  size: 14,
                                  color: AppColors.textMuted,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  userName,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.wifi_off, size: 22, color: AppColors.gold),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Works offline",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  "Cached at registration, no signal needed at the door.",
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.white60,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // wallet pass buttons
                    Row(
                      children: [
                        Expanded(
                          child: _WalletButton(
                            key: const Key("apple-wallet-btn"),
                            label: "Apple Wallet",
                            icon: Icons.wallet,
                            loading: _appleLoading,
                            onTap: () => _fetchPass("apple"),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _WalletButton(
                            key: const Key("google-wallet-btn"),
                            label: "Google Wallet",
                            icon: Icons.account_balance_wallet_outlined,
                            loading: _googleLoading,
                            onTap: () => _fetchPass("google"),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // download PDF ticket
                    GestureDetector(
                      onTap: _pdfLoading ? null : _downloadPdf,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(20),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withAlpha(30)),
                        ),
                        child: _pdfLoading
                            ? const Center(
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.picture_as_pdf_outlined,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    "Download PDF",
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _DarkActionBtn(
                          icon: Icons.calendar_month_outlined,
                          label: "Calendar",
                          onTap: _openCalendar,
                        ),
                        const SizedBox(width: 8),
                        _DarkActionBtn(
                          icon: Icons.place_outlined,
                          label: "Map",
                          onTap: _openMap,
                        ),
                        const SizedBox(width: 8),
                        _DarkActionBtn(
                          icon: Icons.ios_share,
                          label: "Share",
                          onTap: _share,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: double.infinity,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.deep,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Center(
                          child: Text(
                            "Done",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WalletButton extends StatelessWidget {
  const _WalletButton({
    super.key,
    required this.label,
    required this.icon,
    required this.loading,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(20),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withAlpha(30)),
        ),
        child: loading
            ? const Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              )
            : Column(
                children: [
                  Icon(icon, size: 20, color: Colors.white),
                  const SizedBox(height: 5),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _DarkActionBtn extends StatelessWidget {
  const _DarkActionBtn({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(16),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20, color: Colors.white),
              const SizedBox(height: 5),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dialog that displays a digital pass card rendered from the structured
/// JSON payload returned by the participation service.
///
/// Shows event name, date, QR code, and registration code in a card layout.
/// A "Save to Photos" button renders the card to an image via a RepaintBoundary.
class _DigitalPassDialog extends StatefulWidget {
  const _DigitalPassDialog({required this.pass, required this.ticket});
  final WalletPass pass;
  final Ticket ticket;

  @override
  State<_DigitalPassDialog> createState() => _DigitalPassDialogState();
}

class _DigitalPassDialogState extends State<_DigitalPassDialog> {
  final GlobalKey _repaintKey = GlobalKey();
  bool _saving = false;

  Map<String, dynamic> get _fields {
    try {
      final decoded = jsonDecode(widget.pass.payload) as Map<String, dynamic>;
      // prefer pass_fields if present, fall back to top-level keys
      if (decoded.containsKey('pass_fields')) {
        return decoded['pass_fields'] as Map<String, dynamic>;
      }
      return decoded;
    } catch (_) {
      return {};
    }
  }

  String get _registrationCode {
    try {
      final decoded = jsonDecode(widget.pass.payload) as Map<String, dynamic>;
      return decoded['registration_code'] as String? ?? widget.ticket.code;
    } catch (_) {
      return widget.ticket.code;
    }
  }

  /// Renders the RepaintBoundary widget tree to an image and saves it to the
  /// system temp directory. On iOS/Android this path is accessible to the
  /// share sheet; showing a proper "save to photos" requires the
  /// image_gallery_saver or gal package which is not in scope here.
  Future<void> _saveToPhotos() async {
    setState(() => _saving = true);
    try {
      final boundary = _repaintKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) {
        throw StateError('render boundary not found');
      }
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('failed to encode pass image');
      }
      final bytes = byteData.buffer.asUint8List();
      final tmpDir = Directory.systemTemp;
      final file = File(
        '${tmpDir.path}/pass_${widget.pass.registrationId}_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(bytes);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pass image saved to ${file.path}'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not save pass: $e'),
            backgroundColor: AppColors.coral,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fields = _fields;
    final code = _registrationCode;
    final label = widget.pass.isApple ? 'Apple Wallet Pass' : 'Google Wallet Pass';

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // the repaint boundary wraps the card so we can screenshot it
          RepaintBoundary(
            key: _repaintKey,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.deep,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(80),
                    blurRadius: 40,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // header stripe
                  Container(
                    height: 5,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.coral, AppColors.gold],
                      ),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    child: Column(
                      children: [
                        // pass type label
                        Text(
                          label.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                            color: Colors.white54,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // event name
                        Text(
                          widget.ticket.eventTitle,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: -0.3,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        // date and location
                        Text(
                          '${widget.ticket.eventDateTime} • ${widget.ticket.eventLocation}',
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white60,
                          ),
                        ),
                        const SizedBox(height: 20),
                        // QR code
                        Container(
                          width: 160,
                          height: 160,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: QrImageView(
                            data: code,
                            version: QrVersions.auto,
                            eyeStyle: const QrEyeStyle(
                              eyeShape: QrEyeShape.square,
                              color: AppColors.deep,
                            ),
                            dataModuleStyle: const QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: AppColors.deep,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        // registration code
                        Text(
                          code,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.5,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // secondary fields from pass_fields if available
                        if (fields['secondary_fields'] is List)
                          Wrap(
                            spacing: 16,
                            children: [
                              for (final sf
                                  in fields['secondary_fields'] as List)
                                if (sf is Map)
                                  Column(
                                    children: [
                                      Text(
                                        (sf['label'] as String? ?? '').toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 9,
                                          letterSpacing: 1.0,
                                          color: Colors.white38,
                                        ),
                                      ),
                                      Text(
                                        sf['value'] as String? ?? '',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // action row
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _saving ? null : _saveToPhotos,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(20),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withAlpha(30)),
                    ),
                    child: _saving
                        ? const Center(
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.photo_outlined,
                                  size: 16, color: Colors.white),
                              SizedBox(width: 6),
                              Text(
                                'Save to Photos',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: BoxDecoration(
                      color: AppColors.coral,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Done',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
