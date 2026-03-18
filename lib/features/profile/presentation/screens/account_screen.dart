import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:mobile/shared/theme/app_colors.dart';
import 'package:mobile/shared/utils/toast.dart';
import 'package:mobile/shared/widgets/app_text_field.dart';
import 'package:mobile/shared/widgets/eyebrow.dart';
import 'package:mobile/shared/widgets/primary_button.dart';

// ---------------------------------------------------------------------------
// Main account screen
// ---------------------------------------------------------------------------

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authProvider);
    final user = authAsync.valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Security & Account',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.borderColor),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
        children: [
          // ---- Two-Factor Authentication ----
          const _SectionHeader('Two-Factor Authentication'),
          const SizedBox(height: 8),
          _MenuSection(items: [
            _MenuRow(
              icon: Icons.security_outlined,
              label: user?.mfaEnabled == true ? 'Manage 2FA' : 'Enable 2FA',
              trailingText: user?.mfaEnabled == true ? 'ON' : 'OFF',
              trailingColor: user?.mfaEnabled == true ? AppColors.success : AppColors.textMuted,
              onTap: () {
                if (user?.mfaEnabled == true) {
                  _show(context, _DisableMfaSheet(parentRef: ref));
                } else {
                  _show(context, _SetupMfaSheet(parentRef: ref));
                }
              },
            ),
            if (user?.mfaEnabled == true)
              _MenuRow(
                icon: Icons.vpn_key_outlined,
                label: 'Backup codes',
                onTap: () => _show(context, _BackupCodesSheet(parentRef: ref)),
              ),
          ]),
          const SizedBox(height: 24),

          // ---- Active Sessions ----
          const _SectionHeader('Active Sessions'),
          const SizedBox(height: 8),
          _MenuSection(items: [
            _MenuRow(
              icon: Icons.devices_outlined,
              label: 'Manage sessions',
              onTap: () => _show(context, _SessionsSheet(parentRef: ref)),
            ),
          ]),
          const SizedBox(height: 24),

          // ---- Data & Privacy ----
          const _SectionHeader('Data & Privacy'),
          const SizedBox(height: 8),
          _MenuSection(items: [
            _MenuRow(
              icon: Icons.download_outlined,
              label: 'Export my data',
              onTap: () => _show(context, _GdprExportSheet(parentRef: ref)),
            ),
            _MenuRow(
              icon: Icons.delete_sweep_outlined,
              label: 'Request data erasure',
              labelColor: AppColors.warn,
              iconColor: AppColors.warn,
              onTap: () => _show(context, _GdprErasureSheet(parentRef: ref)),
            ),
          ]),
          const SizedBox(height: 24),

          // ---- Danger zone ----
          const _SectionHeader('Danger Zone'),
          const SizedBox(height: 8),
          _MenuSection(items: [
            _MenuRow(
              icon: Icons.person_remove_outlined,
              label: 'Delete account',
              labelColor: AppColors.coral,
              iconColor: AppColors.coral,
              onTap: () => _show(context, _DeleteAccountSheet(parentRef: ref)),
            ),
          ]),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  void _show(BuildContext context, Widget sheet) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => sheet,
    );
  }
}

// ---------------------------------------------------------------------------
// Shared layout helpers (mirrored from profile_screen private classes)
// ---------------------------------------------------------------------------

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        fontFamily: 'monospace',
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
        color: AppColors.textMuted,
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.items});
  final List<_MenuRow> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        children: List.generate(items.length, (i) => Column(
          children: [
            items[i],
            if (i < items.length - 1) const Divider(height: 1, indent: 52, color: AppColors.borderColor),
          ],
        )),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailingText,
    this.trailingColor,
    this.labelColor,
    this.iconColor,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? trailingText;
  final Color? trailingColor, labelColor, iconColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: iconColor ?? AppColors.navy),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: labelColor ?? AppColors.textPrimary),
              ),
            ),
            if (trailingText != null)
              Text(
                trailingText!,
                style: TextStyle(fontFamily: 'monospace', fontSize: 12, fontWeight: FontWeight.w700, color: trailingColor ?? AppColors.textMuted),
              ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared bottom-sheet scaffold
// ---------------------------------------------------------------------------

class _SheetScaffold extends StatelessWidget {
  const _SheetScaffold({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      child: child,
    );
  }
}

// ---------------------------------------------------------------------------
// MFA Setup Sheet
// ---------------------------------------------------------------------------

class _SetupMfaSheet extends ConsumerStatefulWidget {
  const _SetupMfaSheet({required this.parentRef});
  final WidgetRef parentRef;

  @override
  ConsumerState<_SetupMfaSheet> createState() => _SetupMfaSheetState();
}

class _SetupMfaSheetState extends ConsumerState<_SetupMfaSheet> {
  // Steps: idle → loading_setup → confirm → done(backupCodes)
  bool _loadingSetup = false;
  bool _loadingEnable = false;
  String? _secret;
  String? _provisioningUri;
  final _codeCtrl = TextEditingController();
  List<String>? _backupCodes;
  String? _error;

  @override
  void dispose() { _codeCtrl.dispose(); super.dispose(); }

  Future<void> _startSetup() async {
    setState(() { _loadingSetup = true; _error = null; });
    try {
      final result = await ref.read(authRepositoryProvider).mfaSetup();
      setState(() { _secret = result.secret; _provisioningUri = result.provisioningUri; });
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loadingSetup = false);
    }
  }

  Future<void> _enable() async {
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) return;
    setState(() { _loadingEnable = true; _error = null; });
    try {
      final codes = await ref.read(authRepositoryProvider).mfaEnable(code);
      await widget.parentRef.read(authProvider.notifier).refreshProfile();
      setState(() => _backupCodes = codes);
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loadingEnable = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_backupCodes != null) {
      return _SheetScaffold(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.check_circle_outline, color: AppColors.success, size: 48),
            const SizedBox(height: 12),
            const Display('2FA enabled!', size: 20),
            const SizedBox(height: 8),
            const Text(
              'Save these backup codes somewhere safe. Each can only be used once.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.low, borderRadius: BorderRadius.circular(10)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _backupCodes!.map((c) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(c, style: const TextStyle(fontFamily: 'monospace', fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                )).toList(),
              ),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Copy all codes',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: _backupCodes!.join('\n')));
                showSuccessToast(context, 'Backup codes copied');
              },
            ),
            const SizedBox(height: 10),
            PrimaryButton(label: 'Done', onPressed: () => Navigator.pop(context), color: AppColors.low),
          ],
        ),
      );
    }

    if (_secret != null) {
      return _SheetScaffold(
        child: SingleChildScrollView(
          child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Display('Scan QR or enter key', size: 20),
            const SizedBox(height: 8),
            const Text(
              'Open your authenticator app and scan the QR code, or manually enter the secret key below.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.borderColor)),
                child: QrImageView(
                  data: _provisioningUri!,
                  version: QrVersions.auto,
                  size: 180,
                  backgroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: _secret!));
                showSuccessToast(context, 'Secret key copied');
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.low, borderRadius: BorderRadius.circular(10)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Secret key (tap to copy)',
                        style: TextStyle(fontSize: 11, color: AppColors.textMuted, fontFamily: 'monospace')),
                    const SizedBox(height: 4),
                    Text(_secret!,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary, fontFamily: 'monospace')),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _codeCtrl,
              label: 'Enter 6-digit code from app',
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _enable(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: AppColors.coral, fontSize: 13)),
            ],
            const SizedBox(height: 20),
            PrimaryButton(label: 'Activate 2FA', onPressed: _enable, loading: _loadingEnable),
          ],
        ),
        ),
      );
    }

    // Idle / first step
    return _SheetScaffold(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Display('Set up two-factor auth', size: 20),
          const SizedBox(height: 8),
          const Text(
            'Protect your account with an authenticator app like Google Authenticator or Authy.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppColors.coral, fontSize: 13)),
          ],
          const SizedBox(height: 24),
          PrimaryButton(label: 'Begin setup', onPressed: _startSetup, loading: _loadingSetup),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// MFA Disable Sheet
// ---------------------------------------------------------------------------

class _DisableMfaSheet extends ConsumerStatefulWidget {
  const _DisableMfaSheet({required this.parentRef});
  final WidgetRef parentRef;

  @override
  ConsumerState<_DisableMfaSheet> createState() => _DisableMfaSheetState();
}

class _DisableMfaSheetState extends ConsumerState<_DisableMfaSheet> {
  final _codeCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  bool _done = false;

  @override
  void dispose() { _codeCtrl.dispose(); super.dispose(); }

  Future<void> _disable() async {
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) return;
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authRepositoryProvider).mfaDisable(code);
      await widget.parentRef.read(authProvider.notifier).refreshProfile();
      setState(() => _done = true);
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SheetScaffold(
      child: _done
          ? Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.check_circle_outline, color: AppColors.success, size: 48),
              const SizedBox(height: 12),
              const Display('2FA disabled.', size: 20),
              const SizedBox(height: 20),
              PrimaryButton(label: 'Done', onPressed: () => Navigator.pop(context)),
            ])
          : Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Display('Disable 2FA', size: 20),
              const SizedBox(height: 8),
              const Text(
                'Enter a code from your authenticator app or a backup code to confirm.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _codeCtrl,
                label: 'Authentication code',
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _disable(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: const TextStyle(color: AppColors.coral, fontSize: 13)),
              ],
              const SizedBox(height: 20),
              PrimaryButton(label: 'Disable 2FA', onPressed: _disable, loading: _loading, color: AppColors.coral),
            ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Backup Codes Sheet
// ---------------------------------------------------------------------------

class _BackupCodesSheet extends ConsumerStatefulWidget {
  const _BackupCodesSheet({required this.parentRef});
  final WidgetRef parentRef;

  @override
  ConsumerState<_BackupCodesSheet> createState() => _BackupCodesSheetState();
}

class _BackupCodesSheetState extends ConsumerState<_BackupCodesSheet> {
  bool _loadingStatus = true;
  int? _total;
  int? _remaining;
  String? _error;

  // Regenerate flow
  final _codeCtrl = TextEditingController();
  bool _showRegenForm = false;
  bool _loadingRegen = false;
  List<String>? _newCodes;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  @override
  void dispose() { _codeCtrl.dispose(); super.dispose(); }

  Future<void> _loadStatus() async {
    setState(() { _loadingStatus = true; _error = null; });
    try {
      final status = await ref.read(authRepositoryProvider).backupCodesStatus();
      setState(() {
        _total = status['total'] as int?;
        _remaining = status['remaining'] as int?;
      });
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loadingStatus = false);
    }
  }

  Future<void> _regenerate() async {
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) return;
    setState(() { _loadingRegen = true; _error = null; });
    try {
      final codes = await ref.read(authRepositoryProvider).backupCodesRegenerate(code);
      setState(() { _newCodes = codes; _showRegenForm = false; });
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loadingRegen = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SheetScaffold(
      child: _loadingStatus
          ? const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Display('Backup codes', size: 20),
                const SizedBox(height: 8),
                if (_error != null)
                  Text(_error!, style: const TextStyle(color: AppColors.coral, fontSize: 13))
                else if (_remaining != null) ...[
                  Text(
                    '$_remaining of $_total codes remaining.',
                    style: TextStyle(
                      fontSize: 13,
                      color: (_remaining ?? 0) <= 2 ? AppColors.coral : AppColors.textSecondary,
                    ),
                  ),
                  if ((_remaining ?? 0) <= 2)
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text('Consider regenerating your backup codes.',
                          style: TextStyle(fontSize: 12, color: AppColors.warn)),
                    ),
                ],
                if (_newCodes != null) ...[
                  const SizedBox(height: 16),
                  const Text('New backup codes - save these now:',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.low, borderRadius: BorderRadius.circular(10)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _newCodes!.map((c) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(c, style: const TextStyle(fontFamily: 'monospace', fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      )).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: 'Copy all codes',
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _newCodes!.join('\n')));
                      showSuccessToast(context, 'Backup codes copied');
                    },
                  ),
                ] else if (_showRegenForm) ...[
                  const SizedBox(height: 16),
                  const Text('Enter a code from your authenticator app to regenerate:',
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _codeCtrl,
                    label: 'Authentication code',
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _regenerate(),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!, style: const TextStyle(color: AppColors.coral, fontSize: 13)),
                  ],
                  const SizedBox(height: 16),
                  PrimaryButton(label: 'Regenerate codes', onPressed: _regenerate, loading: _loadingRegen),
                  const SizedBox(height: 8),
                  PrimaryButton(label: 'Cancel', onPressed: () => setState(() => _showRegenForm = false), color: AppColors.low),
                ] else ...[
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: 'Regenerate backup codes',
                    onPressed: () => setState(() => _showRegenForm = true),
                  ),
                ],
                const SizedBox(height: 10),
                if (_newCodes != null)
                  PrimaryButton(label: 'Done', onPressed: () => Navigator.pop(context), color: AppColors.low),
              ],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sessions Sheet
// ---------------------------------------------------------------------------

class _SessionsSheet extends ConsumerStatefulWidget {
  const _SessionsSheet({required this.parentRef});
  final WidgetRef parentRef;

  @override
  ConsumerState<_SessionsSheet> createState() => _SessionsSheetState();
}

class _SessionsSheetState extends ConsumerState<_SessionsSheet> {
  bool _loading = true;
  List<Map<String, dynamic>> _sessions = [];
  String? _error;
  String? _revokingJti;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final sessions = await ref.read(authRepositoryProvider).listSessions();
      setState(() => _sessions = sessions);
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _revoke(String jti) async {
    setState(() => _revokingJti = jti);
    try {
      await ref.read(authRepositoryProvider).revokeSession(jti);
      setState(() => _sessions.removeWhere((s) => (s['jti'] as String?) == jti));
    } catch (e) {
      if (mounted) showErrorToast(context, e);
    } finally {
      if (mounted) setState(() => _revokingJti = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SheetScaffold(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: Display('Active sessions', size: 20)),
              IconButton(icon: const Icon(Icons.refresh, size: 20, color: AppColors.textMuted), onPressed: _load),
            ],
          ),
          const SizedBox(height: 4),
          const Text('These are all devices with an active session. Revoke any you don\'t recognise.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          if (_loading)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
          else if (_error != null)
            Text(_error!, style: const TextStyle(color: AppColors.coral, fontSize: 13))
          else if (_sessions.isEmpty)
            const Text('No active sessions found.', style: TextStyle(fontSize: 13, color: AppColors.textMuted))
          else
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.4),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _sessions.length,
                separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.borderColor),
                itemBuilder: (_, i) {
                  final s = _sessions[i];
                  final jti = s['jti'] as String? ?? '';
                  final device = s['device'] as String? ?? s['user_agent'] as String? ?? 'Unknown device';
                  final ip = s['ip_address'] as String? ?? '';
                  final isCurrent = s['is_current'] as bool? ?? false;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(color: AppColors.low, borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.devices_outlined, size: 18, color: AppColors.navy),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Flexible(child: Text(device, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                if (isCurrent) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(4)),
                                    child: const Text('current', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.success)),
                                  ),
                                ],
                              ]),
                              if (ip.isNotEmpty)
                                Text(ip, style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontFamily: 'monospace')),
                            ],
                          ),
                        ),
                        if (!isCurrent)
                          _revokingJti == jti
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                              : TextButton(
                                  onPressed: () => _revoke(jti),
                                  child: const Text('Revoke', style: TextStyle(fontSize: 12, color: AppColors.coral, fontWeight: FontWeight.w700)),
                                ),
                      ],
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// GDPR Export Sheet
// ---------------------------------------------------------------------------

class _GdprExportSheet extends ConsumerStatefulWidget {
  const _GdprExportSheet({required this.parentRef});
  final WidgetRef parentRef;

  @override
  ConsumerState<_GdprExportSheet> createState() => _GdprExportSheetState();
}

class _GdprExportSheetState extends ConsumerState<_GdprExportSheet> {
  bool _loading = false;
  String? _error;
  bool _requested = false;

  Future<void> _export() async {
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authRepositoryProvider).gdprExport();
      setState(() => _requested = true);
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SheetScaffold(
      child: _requested
          ? Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.download_done_outlined, color: AppColors.success, size: 48),
              const SizedBox(height: 12),
              const Display('Export requested', size: 20),
              const SizedBox(height: 8),
              const Text(
                'Your data export has been queued. You will receive an email with a download link shortly.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              PrimaryButton(label: 'Done', onPressed: () => Navigator.pop(context)),
            ])
          : Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Display('Export my data', size: 20),
              const SizedBox(height: 8),
              const Text(
                'Under GDPR Article 20, you have the right to receive a copy of all personal data we hold about you.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: const TextStyle(color: AppColors.coral, fontSize: 13)),
              ],
              const SizedBox(height: 24),
              PrimaryButton(label: 'Request data export', onPressed: _export, loading: _loading),
            ]),
    );
  }
}

// ---------------------------------------------------------------------------
// GDPR Erasure Sheet
// ---------------------------------------------------------------------------

class _GdprErasureSheet extends ConsumerStatefulWidget {
  const _GdprErasureSheet({required this.parentRef});
  final WidgetRef parentRef;

  @override
  ConsumerState<_GdprErasureSheet> createState() => _GdprErasureSheetState();
}

class _GdprErasureSheetState extends ConsumerState<_GdprErasureSheet> {
  bool _loading = false;
  String? _error;
  bool _done = false;
  bool _confirmed = false;

  Future<void> _submit() async {
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authRepositoryProvider).gdprErasure();
      setState(() => _done = true);
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SheetScaffold(
      child: _done
          ? Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.check_circle_outline, color: AppColors.success, size: 48),
              const SizedBox(height: 12),
              const Display('Erasure requested', size: 20),
              const SizedBox(height: 8),
              const Text(
                'Your erasure request has been submitted. We will process it within 30 days as required by GDPR.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              PrimaryButton(label: 'Done', onPressed: () => Navigator.pop(context)),
            ])
          : Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Display('Request data erasure', size: 20),
              const SizedBox(height: 8),
              const Text(
                'Under GDPR Article 17, you can request that we erase all personal data we hold about you. '
                'This cannot be undone and will affect your account access.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => setState(() => _confirmed = !_confirmed),
                child: Row(
                  children: [
                    Checkbox(
                      value: _confirmed,
                      onChanged: (v) => setState(() => _confirmed = v ?? false),
                      activeColor: AppColors.coral,
                    ),
                    const Expanded(
                      child: Text(
                        'I understand this is irreversible and will delete all my data.',
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: const TextStyle(color: AppColors.coral, fontSize: 13)),
              ],
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Submit erasure request',
                onPressed: _confirmed ? _submit : null,
                loading: _loading,
                color: AppColors.coral,
              ),
            ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Delete Account Sheet
// ---------------------------------------------------------------------------

class _DeleteAccountSheet extends ConsumerStatefulWidget {
  const _DeleteAccountSheet({required this.parentRef});
  final WidgetRef parentRef;

  @override
  ConsumerState<_DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends ConsumerState<_DeleteAccountSheet> {
  bool _loading = false;
  String? _error;
  bool _confirmed = false;

  Future<void> _delete() async {
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authRepositoryProvider).deleteAccount();
      await widget.parentRef.read(authProvider.notifier).logout();
      if (mounted) {
        Navigator.pop(context);
        context.go(Routes.login);
      }
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SheetScaffold(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Display('Delete account', size: 20),
          const SizedBox(height: 8),
          const Text(
            'This will permanently delete your account, all tickets, registrations, and personal data. '
            'This action cannot be undone.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => setState(() => _confirmed = !_confirmed),
            child: Row(
              children: [
                Checkbox(
                  value: _confirmed,
                  onChanged: (v) => setState(() => _confirmed = v ?? false),
                  activeColor: AppColors.coral,
                ),
                const Expanded(
                  child: Text(
                    'I understand this is permanent and cannot be recovered.',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: const TextStyle(color: AppColors.coral, fontSize: 13)),
          ],
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Delete my account',
            onPressed: _confirmed ? _delete : null,
            loading: _loading,
            color: AppColors.coral,
          ),
        ],
      ),
    );
  }
}
