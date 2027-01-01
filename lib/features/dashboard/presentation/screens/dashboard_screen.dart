import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/section_header.dart';

import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';

import '../widgets/client_selector.dart';
import '../widgets/statistic_card.dart';
import '../widgets/outreach_card.dart';
import '../widgets/sentiment_chart.dart';
import '../widgets/ward_summary_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshDashboard() async {
    final bloc = context.read<DashboardBloc>();

    if (bloc.state.status == DashboardStatus.loading) {
      return;
    }

    final completed = bloc.stream.firstWhere(
      (state) =>
          state.status == DashboardStatus.success ||
          state.status == DashboardStatus.failure ||
          state.status == DashboardStatus.empty,
    );

    bloc.add(const DashboardRefreshed());

    await completed;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DashboardBloc, DashboardState>(
      listenWhen: (previous, current) =>
          previous.searchQuery != current.searchQuery,
      listener: (context, state) {
        if (_searchController.text != state.searchQuery) {
          _searchController.text = state.searchQuery;
        }
      },
      builder: (context, state) {
        switch (state.status) {
          case DashboardStatus.initial:
          case DashboardStatus.loading:
            return const AppLoading(message: 'Loading constituency data...');

          case DashboardStatus.empty:
            return AppEmptyState(
              icon: Icons.groups_outlined,
              title: 'No clients available',
              message: 'Client information is currently unavailable.',
              buttonTitle: 'Reload',
              onPressed: () {
                context.read<DashboardBloc>().add(const DashboardStarted());
              },
            );

          case DashboardStatus.failure:
            return AppErrorState(
              title: 'Unable to load dashboard',
              message: state.errorMessage,
              onRetry: () {
                context.read<DashboardBloc>().add(const DashboardRefreshed());
              },
            );

          case DashboardStatus.success:
            return _buildDashboard(context, state);
        }
      },
    );
  }

  Widget _buildDashboard(BuildContext context, DashboardState state) {
    final dashboard = state.dashboard;
    final selectedClient = state.selectedClient;

    if (dashboard == null || selectedClient == null) {
      return AppErrorState(
        message: 'Dashboard information is missing.',
        onRetry: () {
          context.read<DashboardBloc>().add(const DashboardStarted());
        },
      );
    }

    final filteredWards = state.filteredWards;

    return RefreshIndicator(
      onRefresh: _refreshDashboard,
      color: AppColors.primary,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Constituency Overview',
                    style: AppTextStyles.heading2,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Monitor constituency performance '
                    'and field activity.',
                    style: AppTextStyles.bodySmall,
                  ),

                  const SizedBox(height: 14),

                  // Clearly identify demonstration data.
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.infoLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'DEMO DATA',
                      style: TextStyle(
                        color: AppColors.info,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Client switcher
                  ClientSelector(
                    clients: state.clients,
                    selectedClient: selectedClient,
                    onChanged: (clientId) {
                      FocusScope.of(context).unfocus();

                      context.read<DashboardBloc>().add(
                        DashboardClientChanged(clientId),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  const SectionHeader(
                    title: 'Key Statistics',
                    subtitle: 'Constituency performance indicators',
                  ),

                  const SizedBox(height: 14),

                  // Statistics
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: StatisticCard(
                          title: 'Total Voters',
                          value: dashboard.totalVoters,
                          icon: Icons.groups_outlined,
                          color: AppColors.info,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatisticCard(
                          title: 'Total Booths',
                          value: dashboard.totalBooths,
                          icon: Icons.how_to_vote_outlined,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: StatisticCard(
                          title: 'Resolved Grievances',
                          value: dashboard.resolvedGrievances,
                          icon: Icons.task_alt_rounded,
                          color: AppColors.success,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatisticCard(
                          title: 'Pending Grievances',
                          value: dashboard.pendingGrievances,
                          icon: Icons.pending_actions,
                          color: AppColors.warning,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  const SectionHeader(
                    title: 'Performance Overview',
                    subtitle: 'Outreach and resolution progress',
                  ),

                  const SizedBox(height: 12),

                  OutreachCard(
                    outreach: dashboard.voterOutreach,
                    resolutionRate: dashboard.resolutionRate,
                  ),

                  const SizedBox(height: 24),

                  const SectionHeader(
                    title: 'Sentiment Overview',
                    subtitle: 'Sample citizen feedback distribution',
                  ),

                  const SizedBox(height: 12),

                  SentimentChart(
                    positive: dashboard.positiveSentiment,
                    neutral: dashboard.neutralSentiment,
                    negative: dashboard.negativeSentiment,
                  ),

                  const SizedBox(height: 24),

                  const SectionHeader(
                    title: 'Ward-wise Summary',
                    subtitle: 'Search and filter sample ward statistics',
                  ),

                  const SizedBox(height: 14),

                  // Ward search
                  TextField(
                    controller: _searchController,
                    onChanged: (query) {
                      context.read<DashboardBloc>().add(
                        DashboardSearchChanged(query),
                      );
                    },
                    decoration: InputDecoration(
                      hintText: 'Search ward or area...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: state.searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();

                                context.read<DashboardBloc>().add(
                                  const DashboardSearchChanged(''),
                                );
                              },
                            )
                          : null,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Ward filters
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildFilterChip(
                        context,
                        title: 'All',
                        filter: WardFilter.all,
                        selectedFilter: state.filter,
                      ),
                      _buildFilterChip(
                        context,
                        title: 'High Pending',
                        filter: WardFilter.highPending,
                        selectedFilter: state.filter,
                      ),
                      _buildFilterChip(
                        context,
                        title: 'Low Outreach',
                        filter: WardFilter.lowOutreach,
                        selectedFilter: state.filter,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Text(
                    '${filteredWards.length} wards found',
                    style: AppTextStyles.bodySmall,
                  ),

                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),

          // Ward list
          if (filteredWards.isEmpty)
            const SliverToBoxAdapter(
              child: AppEmptyState(
                icon: Icons.search_off_rounded,
                title: 'No wards found',
                message: 'Try changing your search or filter.',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final ward = filteredWards[index];

                  return Padding(
                    key: ValueKey(ward.id),
                    padding: const EdgeInsets.only(bottom: 12),
                    child: WardSummaryCard(ward: ward),
                  );
                }, childCount: filteredWards.length),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required String title,
    required WardFilter filter,
    required WardFilter selectedFilter,
  }) {
    final isSelected = filter == selectedFilter;

    return ChoiceChip(
      label: Text(title),
      selected: isSelected,
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      side: BorderSide(
        color: isSelected ? AppColors.primary : AppColors.border,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      onSelected: (_) {
        context.read<DashboardBloc>().add(DashboardFilterChanged(filter));
      },
    );
  }
}
