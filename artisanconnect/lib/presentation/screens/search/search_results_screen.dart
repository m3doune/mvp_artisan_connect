import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/search_filters.dart';
import '../../common/empty_state.dart';
import '../../common/haptic_mixin.dart';
import '../../widgets/search/artisan_card.dart';
import '../../widgets/search/filter_chip.dart';
import 'search_results_notifier.dart';

/// Search results screen — shows filtered artisan list with filter chips,
/// pagination ("Charger plus"), pull-to-refresh, and cache staleness indicator.
class SearchResultsScreen extends ConsumerStatefulWidget {
  final String? query;
  final String? categorySlug;
  final String? zoneName;

  const SearchResultsScreen({
    super.key,
    this.query,
    this.categorySlug,
    this.zoneName,
  });

  @override
  ConsumerState<SearchResultsScreen> createState() =>
      _SearchResultsScreenState();
}

class _SearchResultsScreenState extends ConsumerState<SearchResultsScreen> {
  late SearchFilters _filters;
  final _queryController = TextEditingController();
  bool _isPriceFilterActive = false;
  double _priceSliderValue = 50000;

  @override
  void initState() {
    super.initState();
    _filters = SearchFilters(
      categorySlug: widget.categorySlug,
      zoneName: widget.zoneName,
      query: widget.query,
    );
    _queryController.text = widget.query ?? '';
    // Trigger initial search after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(searchResultsNotifierProvider.notifier).search(_filters);
    });
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchResultsNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text(
          _buildTitle(),
          style: AppTextStyles.title,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.map_outlined),
            onPressed: () {
              // Decorative for MVP
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          _buildSearchBar(),
          // Filter chips row
          _buildFilterChips(),
          // Result count
          if (searchState.asData?.value != null)
            _buildResultCount(searchState.asData!.value),
          // Results list or loading/error state
          Expanded(
            child: searchState.when(
              loading: () => searchState.hasValue
                  ? _buildResultsList(searchState.asData!.value)
                  : const Center(child: CircularProgressIndicator()),
              error: (e, _) => _buildErrorState(),
              data: (state) => _buildResultsList(state),
            ),
          ),
        ],
      ),
    );
  }

  String _buildTitle() {
    if (widget.categorySlug != null && widget.zoneName != null) {
      return '${widget.categorySlug} à ${widget.zoneName}';
    }
    if (widget.categorySlug != null) return widget.categorySlug!;
    if (widget.zoneName != null) return 'Résultats • ${widget.zoneName}';
    return AppStrings.results;
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Row(
          children: [
            const SizedBox(width: AppSpacing.sm),
            Icon(Icons.search, color: AppColors.inkMuted, size: 20),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: TextField(
                controller: _queryController,
                style: AppTextStyles.body,
                decoration: const InputDecoration(
                  hintText: AppStrings.searchPlaceholder,
                  hintStyle: TextStyle(color: AppColors.inkDisabled),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                onSubmitted: (value) {
                  HapticFeedbackHelper.conditional(
                    () => HapticFeedbackHelper.accept(),
                    context,
                  );
                  setState(() {
                    _filters = _filters.copyWith(
                      query: value.isNotEmpty ? value : null,
                    );
                  });
                  ref.read(searchResultsNotifierProvider.notifier).search(_filters);
                },
              ),
            ),
            if (_queryController.text.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 36,
                  minHeight: 36,
                ),
                onPressed: () {
                  setState(() {
                    _queryController.clear();
                    _filters = _filters.copyWith(query: null);
                  });
                  ref.read(searchResultsNotifierProvider.notifier).search(_filters);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        children: [
          SearchFilterChip(
            label: AppStrings.filterRating,
            emoji: '',
            isActive: _filters.minRating != null,
            onChanged: (active) {
              setState(() {
                _filters = _filters.copyWith(
                  minRating: active ? 4.0 : null,
                );
              });
              ref.read(searchResultsNotifierProvider.notifier).search(_filters);
            },
          ),
          const SizedBox(width: AppSpacing.xs),
          SearchFilterChip(
            label: AppStrings.filterPrice,
            emoji: '',
            isActive: _isPriceFilterActive,
            onChanged: (active) {
              if (active) {
                _showPriceSheet();
              } else {
                setState(() {
                  _isPriceFilterActive = false;
                  _filters = _filters.copyWith(maxFee: null);
                });
                ref
                    .read(searchResultsNotifierProvider.notifier)
                    .search(_filters);
              }
            },
          ),
          const SizedBox(width: AppSpacing.xs),
          // Informational chips — always "active" as placeholder
          _buildInfoChip(AppStrings.filterVerified, Icons.check_circle),
          const SizedBox(width: AppSpacing.xs),
          _buildInfoChip(AppStrings.filterAvailable, Icons.check_circle_outline),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String label, IconData icon) {
    return Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary20,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.captionSm.copyWith(
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  void _showPriceSheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Frais de déplacement max',
                    style: AppTextStyles.headline,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Maximum: ${formatFCFA(_priceSliderValue.toInt())}',
                    style: AppTextStyles.title,
                  ),
                  Slider(
                    value: _priceSliderValue,
                    min: 0,
                    max: 50000,
                    divisions: 50,
                    activeColor: AppColors.primary,
                    inactiveColor: AppColors.border,
                    label: formatFCFA(_priceSliderValue.toInt()),
                    onChanged: (v) {
                      setSheetState(() {
                        _priceSliderValue = v;
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _isPriceFilterActive = true;
                          _filters = _filters.copyWith(
                            maxFee: _priceSliderValue.toInt(),
                          );
                        });
                        ref
                            .read(searchResultsNotifierProvider.notifier)
                            .search(_filters);
                        Navigator.of(ctx).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.onPrimary,
                      ),
                      child: const Text('Appliquer'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildResultCount(SearchResultsState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: [
          Text(
            '${state.results.length} ${AppStrings.resultsCount}',
            style: AppTextStyles.caption,
          ),
          if (state.isStale && state.cacheTimestamp != null) ...[
            const Spacer(),
            Text(
              _formatStaleness(state.cacheTimestamp!),
              style: AppTextStyles.caption,
            ),
          ],
        ],
      ),
    );
  }

  String _formatStaleness(DateTime cacheTimestamp) {
    final diff = DateTime.now().difference(cacheTimestamp);
    final minutes = diff.inMinutes;
    return AppStrings.cachedUpdatedAgo.replaceFirst('{X}', '$minutes');
  }

  Widget _buildResultsList(SearchResultsState state) {
    if (state.results.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        HapticFeedbackHelper.conditional(
          () => HapticFeedbackHelper.toggle(),
          context,
        );
        await ref.read(searchResultsNotifierProvider.notifier).refresh();
      },
      child: ListView.separated(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        itemCount: state.results.length + (state.hasMore ? 1 : 0),
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          if (index >= state.results.length) {
            // "Charger plus" button
            return _buildLoadMoreButton(state);
          }
          final artisan = state.results[index];
          return ArtisanCard(
            artisan: artisan,
            onTap: () => context.push('/artisan/${artisan.id}'),
            onReserve: () => context.push('/artisan/${artisan.id}'),
          );
        },
      ),
    );
  }

  Widget _buildLoadMoreButton(SearchResultsState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Center(
        child: TextButton(
          onPressed: state.hasMore
              ? () {
                  ref
                      .read(searchResultsNotifierProvider.notifier)
                      .loadMore();
                }
              : null,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            textStyle: AppTextStyles.bodyStrong,
          ),
          child: Text(AppStrings.loadMore),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const EmptyState(
      icon: Icons.search_off,
      title: AppStrings.emptyNoArtisansHeading,
      subtitle: AppStrings.emptyNoArtisansBody,
    );
  }

  Widget _buildErrorState() {
    return EmptyState(
      icon: Icons.cloud_off,
      title: 'Erreur',
      subtitle: AppStrings.networkError,
      actionLabel: 'Réessayer',
      onAction: () {
        ref.read(searchResultsNotifierProvider.notifier).search(_filters);
      },
    );
  }
}
