import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/dashboard/dashboard_bloc.dart';
import '../blocs/dashboard/dashboard_event.dart';
import '../blocs/dashboard/dashboard_state.dart';
import '../widgets/detection_line_chart.dart';
import '../widgets/alerts_card.dart';
import '../widgets/recent_items_card.dart';
import '../widgets/top_detected_materials_chart.dart';

import 'history_screen.dart';
import 'login_screen.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: _buildAppBar(context),
      body: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is DashboardError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<DashboardBloc>().add(DashboardStarted()),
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
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  // ================= APP BAR =================
  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Image.asset('assets/Logo.png', width: 42, height: 48),
      ),
      title: const Text('EcoCare', style: TextStyle(color: Colors.black)),
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text('Share', style: TextStyle(color: Colors.white)),
          ),
        ),
        PopupMenuButton<String>(
          offset: const Offset(0, 60),
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          icon: const CircleAvatar(
            radius: 18,
            backgroundColor: Colors.grey,
            child: Icon(Icons.person, color: Colors.white),
          ),
          onSelected: (value) {
            if (value == 'login') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            } else if (value == 'settings') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'login',
              child: Row(
                children: [
                  Icon(Icons.login, size: 18),
                  SizedBox(width: 10),
                  Text('Login'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'settings',
              child: Row(
                children: [
                  Icon(Icons.settings, size: 18),
                  SizedBox(width: 10),
                  Text('Settings'),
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

  const _DashboardContent({
    required this.stats,
    required this.recentItems,
    required this.materials,
    required this.alerts,
    required this.accuracyTrend,
  });

  @override
  State<_DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<_DashboardContent> {
  String _selectedChip = 'General';

  Future<void> _onRefresh() async {
    context.read<DashboardBloc>().add(DashboardStarted());
  }

  @override
  Widget build(BuildContext context) {
    return _AnimatedPage(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: RefreshIndicator(
          color: Colors.black,
          displacement: 60,
          onRefresh: _onRefresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            children: [
              _buildFiltersAndSearch(context),
              const SizedBox(height: 20),
              _buildStatCards(context),
              const SizedBox(height: 20),
              _buildChartSection(context),
              const SizedBox(height: 20),
              _buildBottomSection(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFiltersAndSearch(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _filterChip('Mon'),
              _filterChip('Year'),
              _filterChip('Lifetime'),
              _filterChip('General'),
              _filterChip(
                'History',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HistoryScreen(
                        onBack: () => Navigator.pop(context),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ],
      ),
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : const Color(0xFFF2F2F2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildStatCards(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;
    final stats = widget.stats;

    return GridView.count(
      crossAxisCount: isWide ? 3 : 1,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: isWide ? 2.6 : 3.0,
      children: [
        StatCard(
          title: "Today's Detection Rate",
          value: stats.detectionRate,
          subtitle: "+3% month over month",
        ),
        StatCard(
          title: "Total Items Analysed",
          value: stats.totalItems.toString(),
          subtitle: "+2% month over month",
        ),
        StatCard(
          title: "Error / Unknown Items",
          value: stats.errorItems.toString(),
          subtitle: "+1% month over month",
        ),
      ],
    );
  }

  Widget _buildChartSection(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;

    return isWide
        ? Row(
            children: [
              Expanded(flex: 3, child: DetectionLineChart(trendData: widget.accuracyTrend)),
              const SizedBox(width: 16),
              Expanded(flex: 2, child: AlertsCard(alerts: widget.alerts)),
            ],
          )
        : Column(
            children: [
              DetectionLineChart(trendData: widget.accuracyTrend),
              const SizedBox(height: 16),
              AlertsCard(alerts: widget.alerts),
            ],
          );
  }

  Widget _buildBottomSection(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;

    return isWide
        ? Row(
            children: [
              Expanded(flex: 2, child: RecentItemsCard(items: widget.recentItems)),
              const SizedBox(width: 16),
              Expanded(flex: 3, child: TopDetectedMaterialsChart(materials: widget.materials)),
            ],
          )
        : Column(
            children: [
              RecentItemsCard(items: widget.recentItems),
              const SizedBox(height: 16),
              TopDetectedMaterialsChart(materials: widget.materials),
            ],
          );
  }
}

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFEFE),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
                fontSize: 30, fontWeight: FontWeight.bold, letterSpacing: -0.5),
          ),
          const SizedBox(height: 6),
          Text(subtitle,
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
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
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
    );
  }
}
