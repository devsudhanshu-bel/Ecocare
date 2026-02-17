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
      textSkip: "SKIP",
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

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: _buildAppBar(context),
      body: dashboardState.when(
        data: (state) {
          if (state is DashboardLoading) {
            return const Center(
                child: CircularProgressIndicator(color: Colors.black));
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
        loading: () =>
            const Center(child: CircularProgressIndicator(color: Colors.black)),
        error: (err, stack) => Center(child: Text(err.toString())),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Image.asset('assets/Logo.png', width: 42, height: 48),
      ),
      title: Text(
        l10n.appTitle,
        style: const TextStyle(
          color: Colors.black,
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
                color: Colors.black,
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
                  const Icon(Icons.notifications_none_outlined,
                      color: Colors.black),
                  if (unreadCount > 0)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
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
          icon: const CircleAvatar(
            radius: 18,
            backgroundColor: Color(0xFFF0F0F0),
            child: Icon(Icons.person_outline, color: Colors.black, size: 20),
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
              child: Row(
                children: [
                  const Icon(Icons.settings_outlined, size: 20),
                  const SizedBox(width: 12),
                  Text(l10n.settings),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  const Icon(Icons.logout, size: 20, color: Colors.redAccent),
                  const SizedBox(width: 12),
                  Text(l10n.logout,
                      style: const TextStyle(color: Colors.redAccent)),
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
    return _AnimatedPage(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: RefreshIndicator(
          color: Colors.black,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _filterChip('Today',
                  label: l10n.todayDetectionRate.split(' ')[0]), // "Today"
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
                color: Colors.grey.shade300,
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
            prefixIcon: const Icon(Icons.search, size: 20, color: Colors.grey),
            filled: true,
            fillColor: Colors.white,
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
          color: isSelected ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: isSelected ? null : Border.all(color: Colors.grey.shade200),
        ),
        child: Text(
          displayLabel,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildStatCards(BuildContext context, AppLocalizations l10n,
      {Key? key}) {
    final stats = widget.stats;

    return Column(
      key: key,
      children: [
        StatCard(
          title: l10n.todayDetectionRate,
          value: stats.detectionRate,
          subtitle: stats.comparison != '0'
              ? '${stats.comparison}% vs last period'
              : 'Consistent with last period',
          icon: Icons.analytics_outlined,
          color: Colors.blueAccent,
          isPositive: !stats.comparison.startsWith('-'),
        ),
        const SizedBox(height: 16),
        StatCard(
          title: l10n.totalItemsAnalysed,
          value: stats.totalItems.toString(),
          subtitle: stats.comparison != '0'
              ? '${stats.comparison}% volume change'
              : 'Stable volume',
          icon: Icons.inventory_2_outlined,
          color: Colors.greenAccent,
          isPositive: !stats.comparison.startsWith('-'),
        ),
        const SizedBox(height: 16),
        StatCard(
          title: l10n.errorUnknownItems,
          value: stats.errorItems.toString(),
          subtitle: 'Requires attention',
          icon: Icons.error_outline,
          color: Colors.redAccent,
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
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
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
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: isPositive
                        ? Colors.green.shade600
                        : Colors.red.shade600,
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
