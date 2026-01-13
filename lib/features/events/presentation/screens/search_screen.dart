import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sansaar_mobile/core/router/app_router.dart';
import 'package:sansaar_mobile/features/events/presentation/providers/events_provider.dart';
import 'package:sansaar_mobile/features/events/presentation/widgets/event_card.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/app_error_widget.dart';
import 'package:sansaar_mobile/shared/widgets/eyebrow.dart';
import 'package:sansaar_mobile/shared/widgets/loading_widget.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  String _query = '';
  bool _freeOnly = false;
  bool _hasSearched = false;

  static const _recent = [
    'quantum computing',
    'sustainability events',
    'design workshops',
    'climate ethics gala',
  ];

  static const _trending = ['Photography', 'Patron', 'Free events', 'This weekend'];

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _search(String v) {
    setState(() { _query = v; _hasSearched = v.isNotEmpty; });
  }

  @override
  Widget build(BuildContext context) {
    final params = (search: _query.isEmpty ? null : _query, isFree: _freeOnly ? true : null);
    final eventsAsync = _hasSearched ? ref.watch(publicEventsProvider(params)) : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Display('Search', size: 28),
                  const SizedBox(height: 16),

                  // NLP-style search bar (deep border when focused)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _focus.hasFocus ? AppColors.deep : AppColors.borderColor,
                        width: _focus.hasFocus ? 1.5 : 1,
                      ),
                      boxShadow: _focus.hasFocus ? [BoxShadow(color: AppColors.deep.withAlpha(15), blurRadius: 20, offset: const Offset(0, 6))] : null,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, size: 20, color: AppColors.deep),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _ctrl,
                            focusNode: _focus,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                            decoration: const InputDecoration(
                              hintText: 'Search events, institutions…',
                              hintStyle: TextStyle(color: AppColors.textHint, fontSize: 14, fontWeight: FontWeight.w400),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                            onChanged: _search,
                            onSubmitted: _search,
                          ),
                        ),
                        if (_query.isNotEmpty)
                          GestureDetector(
                            onTap: () { _ctrl.clear(); setState(() { _query = ''; _hasSearched = false; }); },
                            child: const Icon(Icons.close, size: 18, color: AppColors.textMuted),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: _hasSearched
                  ? _SearchResults(eventsAsync: eventsAsync!, query: _query, freeOnly: _freeOnly,
                      onFreeToggle: () => setState(() => _freeOnly = !_freeOnly))
                  : _SearchIdle(
                      recent: _recent,
                      trending: _trending,
                      onTap: (q) { _ctrl.text = q; _search(q); },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Idle state: recent + trending ─────────────────────────────────────────────

class _SearchIdle extends StatelessWidget {
  const _SearchIdle({required this.recent, required this.trending, required this.onTap});
  final List<String> recent;
  final List<String> trending;
  final void Function(String) onTap;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 100),
      children: [
        const Eyebrow('TRENDING NOW', color: AppColors.gold),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: trending.map((t) => GestureDetector(
            onTap: () => onTap(t),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: AppColors.peach, borderRadius: BorderRadius.circular(999)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Text('↗ ', style: TextStyle(fontSize: 12, color: AppColors.deep, fontWeight: FontWeight.w700)),
                Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.deep)),
              ]),
            ),
          )).toList(),
        ),
        const SizedBox(height: 24),
        const Eyebrow('RECENT', color: AppColors.textMuted, dot: false),
        const SizedBox(height: 8),
        ...recent.asMap().entries.map((e) => GestureDetector(
          onTap: () => onTap(e.value),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(
              border: e.key < recent.length - 1 ? const Border(bottom: BorderSide(color: AppColors.borderColor)) : null,
            ),
            child: Row(
              children: [
                const Icon(Icons.history, size: 18, color: AppColors.textMuted),
                const SizedBox(width: 12),
                Expanded(child: Text(e.value, style: const TextStyle(fontSize: 14, color: AppColors.textPrimary))),
                const Icon(Icons.north_west, size: 16, color: AppColors.textMuted),
              ],
            ),
          ),
        )),
      ],
    );
  }
}

// ── Active search results ──────────────────────────────────────────────────────

class _SearchResults extends ConsumerWidget {
  const _SearchResults({required this.eventsAsync, required this.query, required this.freeOnly, required this.onFreeToggle});
  final dynamic eventsAsync;
  final String query;
  final bool freeOnly;
  final VoidCallback onFreeToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // NLP parsed card
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.deep, AppColors.navy]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const MonoLabel('● NLP UNDERSTOOD', size: 9.5, color: AppColors.gold, tracking: 1.4),
                const SizedBox(height: 8),
                _NlpRow(label: 'query', value: '"$query"'),
                if (freeOnly) _NlpRow(label: 'price', value: 'Free'),
              ],
            ),
          ),
        ),

        // filter chips
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterPill(label: query, active: true, onRemove: () {}),
                const SizedBox(width: 6),
                _FilterPill(label: 'Free', active: freeOnly, onTap: onFreeToggle),
                const SizedBox(width: 6),
                _FilterPill(label: 'Online', active: false, onTap: () {}),
              ],
            ),
          ),
        ),

        // results
        Expanded(
          child: eventsAsync.when(
            loading: () => const LoadingWidget(),
            error: (e, _) => AppErrorWidget(message: e.toString().replaceFirst('Exception: ', '')),
            data: (events) {
              if (events.isEmpty) return Center(
                child: SerifItalic('No results for "$query".', size: 15, color: AppColors.textMuted),
              );
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 100),
                itemCount: events.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => context.push(Routes.eventDetail(events[i].id)),
                  child: EventCard(event: events[i], index: i),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _NlpRow extends StatelessWidget {
  const _NlpRow({required this.label, required this.value});
  final String label, value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text('$label  →  ', style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Colors.white54, height: 1.7)),
          Text(value, style: const TextStyle(fontFamily: 'monospace', fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white, height: 1.7)),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({required this.label, required this.active, this.onTap, this.onRemove});
  final String label;
  final bool active;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.deep : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: active ? AppColors.deep : AppColors.borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: active ? Colors.white : AppColors.textPrimary)),
            if (active && onRemove != null) ...[
              const SizedBox(width: 4),
              const Icon(Icons.close, size: 12, color: Colors.white),
            ],
          ],
        ),
      ),
    );
  }
}
