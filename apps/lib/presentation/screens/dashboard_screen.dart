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

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(dashboardProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: _buildAppBar(context, ref),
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
                    child: const Text('Retry'),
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

  AppBar _buildAppBar(BuildContext context, WidgetRef ref) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Image.asset('assets/Logo.png', width: 42, height: 48),
      ),
      title: const Text(
        'EcoCare',
        style: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w800,
          fontSize: 20,
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: InkWell(
            onTap: () {}, // share logic
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Share',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ),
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
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'settings',
              child: Row(
                children: [
                  Icon(Icons.settings_outlined, size: 20),
                  SizedBox(width: 12),
                  Text('Settings'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  Icon(Icons.logout, size: 20, color: Colors.redAccent),
                  SizedBox(width: 12),
                  Text('Logout', style: TextStyle(color: Colors.redAccent)),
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

class _DashboardContent extends StatefulWidget {
  final dynamic stats;
  final List<Map<String, dynamic>> recentItems;
  final List<Map<String, dynamic>> materials;
  final Map<String, int> alerts;
  final List<Map<String, dynamic>> accuracyTrend;
  final Future<void> Function() onRefresh;

  const _DashboardContent({
    required this.stats,
    required this.recentItems,
    required this.materials,
    required this.alerts,
    required this.accuracyTrend,
    required this.onRefresh,
  });

  @override
  State<_DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<_DashboardContent> {
  String _selectedChip = 'General';

  @override
  Widget build(BuildContext context) {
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
              _buildFiltersAndSearch(context),
              const SizedBox(height: 24),
              _buildStatCards(context),
              const SizedBox(height: 24),
              _buildChartSection(context),
              const SizedBox(height: 24),
              _buildBottomSection(context),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFiltersAndSearch(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _filterChip('Mon'),
              const SizedBox(width: 8),
              _filterChip('Year'),
              const SizedBox(width: 8),
              _filterChip('Lifetime'),
              const SizedBox(width: 8),
              _filterChip('General'),
              const SizedBox(width: 8),
              _filterChip(
                'History',
                onTap: () => context.push('/history'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          decoration: InputDecoration(
            hintText: 'Search diagnostics...',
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

  Widget _filterChip(String label, {VoidCallback? onTap}) {
    final isSelected = _selectedChip == label;

    return InkWell(
      onTap: () {
        setState(() => _selectedChip = label);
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
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildStatCards(BuildContext context) {
    final stats = widget.stats;

    return Column(
      children: [
        StatCard(
          title: "Today's Detection Rate",
          value: stats.detectionRate,
          subtitle: "+3% month over month",
          icon: Icons.analytics_outlined,
          color: Colors.blueAccent,
        ),
        const SizedBox(height: 16),
        StatCard(
          title: "Total Items Analysed",
          value: stats.totalItems.toString(),
          subtitle: "+2% month over month",
          icon: Icons.inventory_2_outlined,
          color: Colors.greenAccent,
        ),
        const SizedBox(height: 16),
        StatCard(
          title: "Error / Unknown Items",
          value: stats.errorItems.toString(),
          subtitle: "+1% month over month",
          icon: Icons.error_outline,
          color: Colors.redAccent,
        ),
      ],
    );
  }

  Widget _buildChartSection(BuildContext context) {
    return Column(
      children: [
        DetectionLineChart(trendData: widget.accuracyTrend),
        const SizedBox(height: 24),
        AlertsCard(alerts: widget.alerts),
      ],
    );
  }

  Widget _buildBottomSection(BuildContext context) {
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

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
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
                    color: Colors.green.shade600,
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
