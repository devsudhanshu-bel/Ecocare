import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/dashboard_provider.dart';
import '../providers/auth_provider.dart';
import '../blocs/dashboard/dashboard_state.dart';
import '../widgets/detection_line_chart.dart';
import '../widgets/alerts_card.dart';
import '../widgets/recent_items_card.dart';
import '../widgets/top_detected_materials_chart.dart';
import '../providers/notification_provider.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/stat_card.dart';
import '../widgets/dashboard_glass_card.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/api_constants.dart';
import '../../core/providers/service_providers.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final GlobalKey _notificationKey = GlobalKey();
  final GlobalKey _historyKey = GlobalKey();
  final GlobalKey _statsKey = GlobalKey();

  late TutorialCoachMark tutorialCoachMark;
  List<TargetFocus> targets = [];

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 500), () {
      _showTutorial();
    });
  }

  void _showTutorial() {
    final onboarding = ref.read(onboardingProvider);
    if (onboarding.seenDashboardTour) return;

    final l10n = AppLocalizations.of(context)!;
    _initTargets(l10n);
    tutorialCoachMark = TutorialCoachMark(
      targets: targets,
      colorShadow: AppColors.primary,
      textSkip: l10n.skip,
      paddingFocus: 10,
      opacityShadow: 0.8,
      onFinish: () {
        ref.read(onboardingProvider.notifier).completeDashboardTour();
      },
      onSkip: () {
        ref.read(onboardingProvider.notifier).completeDashboardTour();
        return true;
      },
    )..show(context: context);
  }

  void _initTargets(AppLocalizations l10n) {
    targets.clear();
    targets.add(
      TargetFocus(
        identify: "history",
        keyTarget: _historyKey,
        contents: [
          TargetContent(
            align: ContentAlign.bottom,
            builder: (context, controller) {
              return _buildTutorialContent(
                l10n.history,
                l10n.historyTourDesc,
              );
            },
          ),
        ],
      ),
    );
    targets.add(
      TargetFocus(
        identify: "notification",
        keyTarget: _notificationKey,
        contents: [
          TargetContent(
            align: ContentAlign.bottom,
            builder: (context, controller) {
              return _buildTutorialContent(
                l10n.notifications,
                l10n.notificationsTourDesc,
              );
            },
          ),
        ],
      ),
    );
    targets.add(
      TargetFocus(
        identify: "stats",
        keyTarget: _statsKey,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            builder: (context, controller) {
              return _buildTutorialContent(
                l10n.todayDetectionRate,
                l10n.statsTourDesc,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTutorialContent(String title, String description) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 20,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          description,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(dashboardProvider);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: dashboardState.when(
        data: (state) {
          if (state is DashboardLoading) {
            return Center(
                child: CircularProgressIndicator(
                    color: theme.colorScheme.onSurface));
          }
          if (state is DashboardError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () =>
                        ref.read(dashboardProvider.notifier).refresh(),
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            );
          }
          if (state is DashboardLoaded) {
            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildSliverAppBar(context, state),
                SliverToBoxAdapter(
                  child: _DashboardContent(
                    stats: state.stats,
                    recentItems: state.recentItems,
                    materials: state.materials,
                    alerts: state.alerts,
                    accuracyTrend: state.accuracyTrend,
                    selectedRange: state.selectedRange,
                    searchQuery: state.searchQuery,
                    onRefresh: () =>
                        ref.read(dashboardProvider.notifier).refresh(),
                    historyKey: _historyKey,
                    statsKey: _statsKey,
                  ),
                ),
              ],
            );
          }
          return const SizedBox.shrink();
        },
        loading: () => Center(
            child:
                CircularProgressIndicator(color: theme.colorScheme.onSurface)),
        error: (err, stack) => Center(child: Text(err.toString())),
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, DashboardLoaded state) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      stretch: true,
      backgroundColor: theme.scaffoldBackgroundColor,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [
          StretchMode.blurBackground,
          StretchMode.zoomBackground
        ],
        centerTitle: false,
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
        title: Text(
          l10n.appTitle,
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w900,
            fontSize: 22,
            letterSpacing: -0.5,
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: IconButton(
            onPressed: () => _showTutorial(),
            icon: Icon(Icons.help_outline,
                color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
        _buildActionButtons(context),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final theme = Theme.of(context);
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    return Row(
      children: [
        Stack(
          children: [
            IconButton(
              key: _notificationKey,
              icon: Icon(Icons.notifications_none_rounded,
                  color: theme.colorScheme.onSurface),
              onPressed: () => context.push('/notifications'),
            ),
            if (unreadCount > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                      color: Colors.red, shape: BoxShape.circle),
                  constraints: const BoxConstraints(minWidth: 8, minHeight: 8),
                ),
              ),
          ],
        ),
        const SizedBox(width: 4),
        PopupMenuButton<String>(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          icon: CircleAvatar(
            radius: 16,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            child: Icon(Icons.person_outline,
                color: theme.colorScheme.onSurfaceVariant, size: 20),
          ),
          onSelected: (value) {
            if (value == 'logout') {
              ref.read(authProvider.notifier).logout();
            } else if (value == 'settings') {
              context.push('/settings');
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'settings',
              child: Row(children: [
                const Icon(Icons.settings_outlined, size: 20),
                const SizedBox(width: 12),
                Text(AppLocalizations.of(context)!.settings)
              ]),
            ),
            PopupMenuItem(
              value: 'logout',
              child: Row(children: [
                const Icon(Icons.logout, size: 20, color: Colors.red),
                const SizedBox(width: 12),
                Text(AppLocalizations.of(context)!.logout,
                    style: const TextStyle(color: Colors.red))
              ]),
            ),
          ],
        ),
      ],
    );
  }
}

class _DashboardContent extends ConsumerStatefulWidget {
  final dynamic stats;
  final List<Map<String, dynamic>> recentItems;
  final List<Map<String, dynamic>> materials;
  final Map<String, int> alerts;
  final List<Map<String, dynamic>> accuracyTrend;
  final String selectedRange;
  final String searchQuery;
  final Future<void> Function() onRefresh;
  final Key? historyKey;
  final Key? statsKey;

  const _DashboardContent({
    required this.stats,
    required this.recentItems,
    required this.materials,
    required this.alerts,
    required this.accuracyTrend,
    required this.selectedRange,
    required this.searchQuery,
    required this.onRefresh,
    this.historyKey,
    this.statsKey,
  });

  @override
  ConsumerState<_DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends ConsumerState<_DashboardContent> {
  late String _selectedRange;
  Timer? _debounce;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Normalize case to match UI chips (Title Case) vs internal lowercase
    _selectedRange = widget.selectedRange[0].toUpperCase() +
        widget.selectedRange.substring(1).toLowerCase();
    // Handle 'today' -> 'Today', 'week' -> 'Week', etc.
    if (_selectedRange == 'Lifetime') {
      _selectedRange = 'Lifetime'; // Just ensuring
    }
    _searchController.text = widget.searchQuery;
  }

  @override
  void didUpdateWidget(_DashboardContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedRange != oldWidget.selectedRange) {
      _selectedRange = widget.selectedRange[0].toUpperCase() +
          widget.selectedRange.substring(1).toLowerCase();
    }
    if (widget.searchQuery != oldWidget.searchQuery &&
        widget.searchQuery != _searchController.text) {
      _searchController.text = widget.searchQuery;
      // Move cursor to end
      _searchController.selection = TextSelection.fromPosition(
          TextPosition(offset: _searchController.text.length));
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      ref.read(dashboardProvider.notifier).setSearch(query);
    });
  }

  void _onRangeSelected(String range) {
    setState(() => _selectedRange = range);
    ref.read(dashboardProvider.notifier).setRange(range.toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return _AnimatedPage(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _buildFiltersAndSearch(context, l10n),
          ),
          const SizedBox(height: 24),
          _buildStatGrid(context, l10n, key: widget.statsKey),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _buildChartSection(context, l10n),
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _buildBottomSection(context, l10n),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildFiltersAndSearch(BuildContext context, AppLocalizations l10n) {
    var todayLabel = l10n.todayDetectionRate.split(' ')[0];
    // Fallback if split fails or localization structure changes
    if (todayLabel.isEmpty) todayLabel = "Today";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _filterChip('Today', label: todayLabel), // "Today"
              const SizedBox(width: 8),
              _filterChip('Week', label: l10n.weekly),
              const SizedBox(width: 8),
              _filterChip('Month', label: l10n.monthly),
              const SizedBox(width: 8),
              _filterChip('Year', label: l10n.yearly),
              const SizedBox(width: 8),
              _filterChip('Lifetime', label: l10n.lifetime),
              const SizedBox(width: 8),
              Container(
                width: 1,
                height: 24,
                color: Theme.of(context).dividerColor,
                margin: const EdgeInsets.symmetric(horizontal: 4),
              ),
              const SizedBox(width: 8),
              _filterChip(
                'History',
                label: l10n.history,
                key: widget.historyKey,
                onTap: () => context.push('/history'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _searchController,
          onChanged: _onSearchChanged,
          onSubmitted: (value) {
            _debounce?.cancel();
            ref.read(dashboardProvider.notifier).setSearch(value);
          },
          decoration: InputDecoration(
            hintText: '${l10n.search}...',
            prefixIcon: Icon(Icons.search,
                size: 20, color: Theme.of(context).hintColor),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 20),
                    onPressed: () {
                      _searchController.clear();
                      _onSearchChanged('');
                    },
                  )
                : null,
            filled: true,
            fillColor: Theme.of(context).colorScheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 0),
          ),
        ),
      ],
    );
  }

  Widget _filterChip(String value,
      {String? label, VoidCallback? onTap, Key? key}) {
    final isSelected = _selectedRange == value;
    final displayLabel = label ?? value;
    final theme = Theme.of(context);

    return InkWell(
      key: key,
      onTap: () {
        if (value != 'History') {
          _onRangeSelected(value);
        }
        if (onTap != null) onTap();
      },
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.onSurface
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? null
              : Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Text(
          displayLabel,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected
                ? theme.colorScheme.surface
                : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }

  Widget _buildStatGrid(BuildContext context, AppLocalizations l10n,
      {Key? key}) {
    final stats = widget.stats;
    final colors = Theme.of(context).extension<CustomColors>()!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.count(
        key: key,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.1,
        children: [
          StatCard(
            title: l10n.todayDetectionRate,
            value: stats.detectionRate,
            subtitle: stats.comparison != '0' ? '${stats.comparison}%' : '',
            icon: Icons.auto_graph_rounded,
            color: colors.info ?? Colors.blue,
            isPositive: !stats.comparison.startsWith('-'),
          ),
          StatCard(
            title: l10n.totalItemsAnalysed,
            value: stats.totalItems.toString(),
            subtitle: stats.comparison != '0' ? '${stats.comparison}%' : '',
            icon: Icons.dataset_rounded,
            color: colors.success ?? Colors.green,
            isPositive: !stats.comparison.startsWith('-'),
          ),
          StatCard(
            title: l10n.errorUnknownItems,
            value: stats.errorItems.toString(),
            subtitle: l10n.requiresAttention,
            icon: Icons.error_rounded,
            color: Theme.of(context).colorScheme.error,
            isPositive: false,
          ),
          _buildShareCard(context, l10n),
        ],
      ),
    );
  }

  Widget _buildShareCard(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    return DashboardGlassCard(
      padding: EdgeInsets.zero,
      color: theme.colorScheme.primary,
      opacity: 0.15,
      borderRadius: 24,
      child: InkWell(
        onTap: _handleShare,
        borderRadius: BorderRadius.circular(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child:
                  Icon(Icons.share_rounded, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.share,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleShare() async {
    try {
      final secureStorage = ref.read(secureStorageProvider);
      final token = await secureStorage.read('token');
      if (token == null) return;
      final url = Uri.parse(
          '${ApiConstants.baseUrl}${ApiConstants.reportCSVEndpoint}?token=$token');
      if (!mounted) return;
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }

  Widget _buildChartSection(BuildContext context, AppLocalizations l10n) {
    return Column(
      children: [
        DetectionLineChart(trendData: widget.accuracyTrend),
        const SizedBox(height: 24),
        AlertsCard(alerts: widget.alerts),
      ],
    );
  }

  Widget _buildBottomSection(BuildContext context, AppLocalizations l10n) {
    return Column(
      children: [
        RecentItemsCard(items: widget.recentItems),
        const SizedBox(height: 24),
        TopDetectedMaterialsChart(materials: widget.materials),
      ],
    );
  }
}

class _AnimatedPage extends StatelessWidget {
  final Widget child;
  const _AnimatedPage({required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
    );
  }
}
