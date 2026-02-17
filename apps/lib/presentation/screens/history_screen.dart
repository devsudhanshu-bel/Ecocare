import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/di/service_locator.dart';
import '../blocs/history/history_bloc.dart';
import '../blocs/history/history_event.dart';
import '../blocs/history/history_state.dart';
import '../widgets/history/history_card.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

class HistoryScreen extends StatelessWidget {
  final VoidCallback onBack;

  const HistoryScreen({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (_) => getIt<HistoryBloc>()..add(const HistoryStarted()),
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.detectionHistory),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: onBack,
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                // Refresh will be handled by HistoryRefreshed
              },
            ),
          ],
        ),
        body: const _HistoryContent(),
      ),
    );
  }
}

class _HistoryContent extends StatefulWidget {
  const _HistoryContent();

  @override
  State<_HistoryContent> createState() => _HistoryContentState();
}

class _HistoryContentState extends State<_HistoryContent> {
  String _selectedFilter = 'All';
  int? _minConfidence;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<HistoryBloc>().add(HistoryLoadMore());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  void _applyFilters() {
    context.read<HistoryBloc>().add(HistoryFilterChanged(
          type: _selectedFilter == 'All' ? null : _selectedFilter,
          search:
              _searchController.text.isEmpty ? null : _searchController.text,
          minConfidence: _minConfidence,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        // FILTER & SEARCH
        Container(
          color: Theme.of(context).cardColor,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Search
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            _applyFilters();
                          },
                        )
                      : null,
                ),
                onSubmitted: (_) => _applyFilters(),
                onChanged: (val) {
                  // Optional: Debounce search
                  if (val.isEmpty) _applyFilters();
                },
              ),
              const SizedBox(height: 16),
              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip(l10n.all, 'All'),
                    const SizedBox(width: 8),
                    _buildFilterChip(l10n.smartphone, 'Smartphone'),
                    const SizedBox(width: 8),
                    _buildFilterChip(l10n.laptop, 'Laptop'),
                    const SizedBox(width: 8),
                    _buildFilterChip(l10n.tablet, 'Tablet'),
                    const SizedBox(width: 16),
                    const VerticalDivider(width: 1, indent: 10, endIndent: 10),
                    const SizedBox(width: 16),
                    _buildConfidenceChip(null, l10n.anyConfidence),
                    const SizedBox(width: 8),
                    _buildConfidenceChip(70, '70%+'),
                    const SizedBox(width: 8),
                    _buildConfidenceChip(90, '90%+'),
                  ],
                ),
              ),
            ],
          ),
        ),

        // LIST
        Expanded(
          child: BlocBuilder<HistoryBloc, HistoryState>(
            builder: (context, state) {
              if (state is HistoryLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is HistoryError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(state.message,
                          style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => _applyFilters(),
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                );
              }

              if (state is HistoryLoaded) {
                if (state.history.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.history,
                            size: 64, color: AppColors.gray300),
                        const SizedBox(height: 16),
                        Text(
                          l10n.noHistoryFound,
                          style: const TextStyle(
                              color: AppColors.gray600, fontSize: 16),
                        ),
                        if (_searchController.text.isNotEmpty ||
                            _selectedFilter != 'All' ||
                            _minConfidence != null)
                          TextButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _selectedFilter = 'All';
                                _minConfidence = null;
                              });
                              _applyFilters();
                            },
                            child: Text(l10n.clearFilters),
                          ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: state.hasReachedMax
                      ? state.history.length
                      : state.history.length + 1,
                  itemBuilder: (context, index) {
                    if (index >= state.history.length) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: HistoryCard(product: state.history[index]),
                    );
                  },
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (bool selected) {
        if (selected) {
          setState(() {
            _selectedFilter = label;
          });
          _applyFilters();
        }
      },
    );
  }

  Widget _buildConfidenceChip(int? value, String label) {
    final isSelected = _minConfidence == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (bool selected) {
        if (selected) {
          setState(() {
            _minConfidence = value;
          });
          _applyFilters();
        }
      },
      avatar: value != null ? const Icon(Icons.verified, size: 14) : null,
    );
  }
}
