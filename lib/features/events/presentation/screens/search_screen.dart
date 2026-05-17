import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sansaar_mobile/features/events/presentation/providers/events_provider.dart';
import 'package:sansaar_mobile/features/events/presentation/widgets/event_card.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';
import 'package:sansaar_mobile/shared/widgets/app_error_widget.dart';
import 'package:sansaar_mobile/shared/widgets/loading_widget.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _ctrl = TextEditingController();
  String _query = '';
  bool _freeOnly = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final params = (search: _query.isEmpty ? null : _query, isFree: _freeOnly ? true : null);
    final eventsAsync = ref.watch(publicEventsProvider(params));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: TextField(
          controller: _ctrl,
          autofocus: false,
          decoration: InputDecoration(
            hintText: 'Search events...',
            hintStyle: const TextStyle(color: AppColors.textMuted, fontFamily: 'Manrope'),
            border: InputBorder.none,
            prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, color: AppColors.textMuted),
                    onPressed: () {
                      _ctrl.clear();
                      setState(() => _query = '');
                    },
                  )
                : null,
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
      ),
      body: Column(
        children: [
          // filter bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Free only', style: TextStyle(fontFamily: 'Manrope', fontSize: 12)),
                  selected: _freeOnly,
                  onSelected: (v) => setState(() => _freeOnly = v),
                  selectedColor: AppColors.navy.withAlpha(20),
                  checkmarkColor: AppColors.navy,
                  side: BorderSide(color: _freeOnly ? AppColors.navy : const Color(0xFFE0DFD8)),
                ),
              ],
            ),
          ),
          Expanded(
            child: eventsAsync.when(
              loading: () => const LoadingWidget(),
              error: (e, _) => AppErrorWidget(
                message: e.toString().replaceFirst('Exception: ', ''),
                onRetry: () => ref.invalidate(publicEventsProvider(params)),
              ),
              data: (events) {
                if (events.isEmpty) {
                  return Center(
                    child: Text(
                      _query.isEmpty ? 'Search for events above.' : 'No results for "$_query".',
                      style: const TextStyle(color: AppColors.textMuted, fontFamily: 'Manrope'),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: events.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => EventCard(event: events[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
