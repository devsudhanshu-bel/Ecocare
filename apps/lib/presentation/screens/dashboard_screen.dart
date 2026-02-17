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
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: _buildAppBar(context),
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
            return _DashboardContent(
              stats: state.stats,
              recentItems: state.recentItems,
              materials: state.materials,
              alerts: state.alerts,
              accuracyTrend: state.accuracyTrend,
              onRefresh: () => ref.read(dashboardProvider.notifier).refresh(),
              historyKey: _historyKey,
              statsKey: _statsKey,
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

  AppBar _buildAppBar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.extension<CustomColors>()!;

    return AppBar(
      backgroundColor: theme.appBarTheme.backgroundColor,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Image.asset('assets/Logo.png', width: 42, height: 48),
      ),
      title: Text(
        l10n.appTitle,
        style: TextStyle(
          color: theme.appBarTheme.titleTextStyle?.color,
          fontWeight: FontWeight.w800,
          fontSize: 20,
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: InkWell(
            onTap: () async {
              try {
                final secureStorage = ref.read(secureStorageProvider);
                final token = await secureStorage.read('token');
                if (token == null) return;

                final url = Uri.parse(
                    '${ApiConstants.baseUrl}${ApiConstants.reportCSVEndpoint}?token=$token');

                if (!context.mounted) return;
                if (await canLaunchUrl(url)) {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Could not launch report URL')),
                    );
                  }
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                l10n.share,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ),
        Consumer(
          builder: (context, ref, child) {
            final unreadCount = ref.watch(unreadNotificationCountProvider);
            return IconButton(
              key: _notificationKey,
              icon: Stack(
                children: [
                  Icon(Icons.notifications_none_outlined,
                      color: theme.iconTheme.color),
                  if (unreadCount > 0)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: colors.success ??
                              Colors
                                  .red, // Using success but red is standard for badge
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 14,
                          minHeight: 14,
                        ),
                        child: Text(
                          unreadCount > 9 ? '9+' : unreadCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              onPressed: () => context.push('/notifications'),
            );
          },
        ),
        const SizedBox(width: 4),
        PopupMenuButton<String>(
          offset: const Offset(0, 50),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          icon: CircleAvatar(
            radius: 18,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            child: Icon(Icons.person_outline,
                color: theme.colorScheme.onSurfaceVariant, size: 20),
          ),
          color: theme.popupMenuTheme.color ?? theme.colorScheme.surface,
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
              child: Row(
                children: [
                  Icon(Icons.settings_outlined,
                      size: 20, color: theme.colorScheme.onSurface),
                  const SizedBox(width: 12),
                  Text(l10n.settings,
                      style: TextStyle(color: theme.colorScheme.onSurface)),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  Icon(Icons.logout, size: 20, color: theme.colorScheme.error),
                  const SizedBox(width: 12),
                  Text(l10n.logout,
                      style: TextStyle(color: theme.colorScheme.error)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(width: 12),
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
  final Future<void> Function() onRefresh;
  final Key? historyKey;
  final Key? statsKey;

  const _DashboardContent({
    required this.stats,
    required this.recentItems,
    required this.materials,
    required this.alerts,
    required this.accuracyTrend,
    required this.onRefresh,
    this.historyKey,
    this.statsKey,
  });

  @override
  ConsumerState<_DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends ConsumerState<_DashboardContent> {
  String _selectedRange = 'Today';

  void _onRangeSelected(String range) {
    setState(() => _selectedRange = range);
    ref.read(dashboardProvider.notifier).setRange(range.toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return _AnimatedPage(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: RefreshIndicator(
          color: theme.colorScheme.primary,
          onRefresh: widget.onRefresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            children: [
              const SizedBox(height: 16),
              _buildFiltersAndSearch(context, l10n),
              const SizedBox(height: 24),
              _buildStatCards(context, l10n, key: widget.statsKey),
              const SizedBox(height: 24),
              _buildChartSection(context, l10n),
              const SizedBox(height: 24),
              _buildBottomSection(context, l10n),
              const SizedBox(height: 24),
            ],
          ),
        ),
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
          decoration: InputDecoration(
            hintText: '${l10n.search}...',
            prefixIcon: Icon(Icons.search,
                size: 20, color: Theme.of(context).hintColor),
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

  Widget _buildStatCards(BuildContext context, AppLocalizations l10n,
      {Key? key}) {
    final stats = widget.stats;
    final colors = Theme.of(context).extension<CustomColors>()!;

    return Column(
      key: key,
      children: [
        StatCard(
          title: l10n.todayDetectionRate,
          value: stats.detectionRate,
          subtitle: stats.comparison != '0'
              ? '${stats.comparison}% ${l10n.vsLastPeriod}'
              : l10n.consistentWithLastPeriod,
          icon: Icons.analytics_outlined,
          color:
              colors.info ?? Colors.blueAccent, // Use custom color or fallback
          isPositive: !stats.comparison.startsWith('-'),
        ),
        const SizedBox(height: 16),
        StatCard(
          title: l10n.totalItemsAnalysed,
          value: stats.totalItems.toString(),
          subtitle: stats.comparison != '0'
              ? '${stats.comparison}% ${l10n.volumeChange}'
              : l10n.stableVolume,
          icon: Icons.inventory_2_outlined,
          color: colors.success ?? Colors.greenAccent,
          isPositive: !stats.comparison.startsWith('-'),
        ),
        const SizedBox(height: 16),
        StatCard(
          title: l10n.errorUnknownItems,
          value: stats.errorItems.toString(),
          subtitle: l10n.requiresAttention,
          icon: Icons.error_outline,
          color: Theme.of(context).colorScheme.error,
          isPositive: false,
        ),
      ],
    );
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

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isPositive;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.isPositive = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<CustomColors>()!;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: isPositive
                        ? (colors.success ?? Colors.green)
                        : theme.colorScheme.error,
                    fontWeight: FontWeight.w600,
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
