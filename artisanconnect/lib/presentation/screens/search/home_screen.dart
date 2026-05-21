import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../di/auth_providers.dart';
import '../../../di/search_providers.dart';
import '../../../domain/entities/artisan_search_result.dart';
import '../../../domain/entities/search_filters.dart';
import '../../../services/location_service.dart';
import '../../common/empty_state.dart';
import '../../common/haptic_mixin.dart';
import '../../widgets/search/artisan_card.dart';
import '../../widgets/search/category_grid.dart';
import '../../widgets/search/zone_selector.dart';

/// Home tab screen — replaces Phase 1 placeholder.
///
/// Shows: greeting + search bar + zone selector + category grid +
/// "Populaires près de vous" section with 3 verified artisan cards.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _zoneName;
  List<ArtisanSearchResult> _popularArtisans = [];
  bool _isLoadingPopular = false;
  String? _popularError;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _detectZone();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchPopularArtisans();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _detectZone() async {
    final locationService = LocationService();
    try {
      final hasPermission = await locationService.checkPermission();
      if (hasPermission) {
        await locationService.getCurrentLatLng();
      } else {
        final granted = await locationService.requestPermission();
        if (granted) {
          await locationService.getCurrentLatLng();
        }
      }
    } catch (_) {
      // GPS unavailable — user can select zone manually
    }
    // Zone matching via ZoneMatcher deferred — user can select manually
    // via the ZoneSelector dropdown (D-06).
    // If GPS fails, _zoneName stays null and ZoneSelector shows fallback.
  }

  Future<void> _fetchPopularArtisans() async {
    setState(() {
      _isLoadingPopular = true;
      _popularError = null;
    });

    try {
      final searchRepository = ref.read(searchRepositoryProvider);
      final filters = SearchFilters(
        zoneName: _zoneName,
        limit: 3,
        minRating: 0,
      );
      final results = await searchRepository.searchArtisans(filters);
      // Filter verified only in memory (defense-in-depth)
      final verified = results
          .where((a) => a.isVerified || a.isVerifiedPlus)
          .toList();
      setState(() {
        _popularArtisans = verified;
        _isLoadingPopular = false;
      });
    } catch (e) {
      setState(() {
        _popularError = e.toString();
        _isLoadingPopular = false;
      });
    }
  }

  void _onZoneChanged(String zoneName) {
    setState(() {
      _zoneName = zoneName;
    });
    _fetchPopularArtisans();
  }

  void _onSearchSubmit(String query) {
    if (query.trim().isNotEmpty) {
      HapticFeedbackHelper.conditional(
        () => HapticFeedbackHelper.accept(),
        context,
      );
      context.push('/search?query=${Uri.encodeComponent(query.trim())}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final user = authState.value;
    final firstName = user?.firstName ?? '';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.screenPaddingV,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar: avatar + greeting + bell
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.surface2,
                    backgroundImage: user?.avatarUrl != null
                        ? NetworkImage(user!.avatarUrl!)
                        : null,
                    child: user?.avatarUrl == null
                        ? Text(
                            firstName.isNotEmpty ? firstName[0] : '?',
                            style: AppTextStyles.bodyStrong,
                          )
                        : null,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      firstName.isNotEmpty
                          ? '${AppStrings.homeGreetingPrefix}, $firstName'
                          : AppStrings.homeGreetingPrefix,
                      style: AppTextStyles.title,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () {},
                    color: AppColors.ink,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              // Search bar
              TextField(
                controller: _searchController,
                onSubmitted: _onSearchSubmit,
                decoration: InputDecoration(
                  hintText: AppStrings.searchPlaceholder,
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.inkMuted,
                  ),
                  filled: true,
                  fillColor: AppColors.surface2,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  hintStyle: const TextStyle(
                    color: AppColors.inkDisabled,
                    fontSize: 15,
                    fontFamily: 'Inter',
                  ),
                ),
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 15,
                  fontFamily: 'Inter',
                ),
                textInputAction: TextInputAction.search,
              ),
              const SizedBox(height: AppSpacing.sm),
              // Zone selector
              ZoneSelector(
                zoneName: _zoneName,
                onChanged: _onZoneChanged,
              ),
              const SizedBox(height: AppSpacing.md),
              // Categories section
              Text(
                AppStrings.categoriesTitle,
                style: AppTextStyles.headline,
              ),
              const SizedBox(height: AppSpacing.sm),
              CategoryGrid(
                onCategoryTap: (slug) {
                  HapticFeedbackHelper.conditional(
                    () => HapticFeedbackHelper.accept(),
                    context,
                  );
                  context.push('/search?category=$slug');
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              // Popular artisans section
              Text(
                AppStrings.popularNearby,
                style: AppTextStyles.headline,
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildPopularSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPopularSection() {
    if (_isLoadingPopular) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_popularError != null || _popularArtisans.isEmpty) {
      return const EmptyState(
        icon: Icons.person_outline,
        title: AppStrings.emptyNoPopularHeading,
        subtitle: AppStrings.emptyNoPopularBody,
      );
    }

    return Column(
      children: [
        ..._popularArtisans.map((artisan) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: ArtisanCard(
                artisan: artisan,
                onTap: () => context.push('/artisan/${artisan.id}'),
                onReserve: () {
                  context.push('/artisan/${artisan.id}');
                },
              ),
            )),
        const SizedBox(height: AppSpacing.xs),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => context.push('/search?zone=$_zoneName'),
            child: Text(
              AppStrings.seeAll,
              style: AppTextStyles.bodyStrong.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
