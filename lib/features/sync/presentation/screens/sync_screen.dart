import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/services/photo_storage_service.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/connectivity_banner.dart';

import '../../../connectivity/bloc/connectivity_bloc.dart';

import '../../../grievance/domain/entities/grievance_entity.dart';

import '../bloc/sync_bloc.dart';
import '../bloc/sync_event.dart';
import '../bloc/sync_state.dart';

import '../widgets/grievance_queue_card.dart';

class SyncScreen extends StatelessWidget {
  const SyncScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final online = context.watch<ConnectivityBloc>().state.isOnline;

    return BlocConsumer<SyncBloc, SyncState>(
      listenWhen: (previous, current) =>
          previous.message != current.message && current.message.isNotEmpty,

      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              backgroundColor: state.failed > 0
                  ? AppColors.warning
                  : AppColors.success,
              content: Text(state.message),
            ),
          );
      },

      builder: (context, state) {
        final bloc = context.read<SyncBloc>();

        if (state.status == SyncStatus.initial ||
            state.status == SyncStatus.loading) {
          return const AppLoading(message: 'Loading saved grievances...');
        }

        if (state.status == SyncStatus.failure) {
          return AppErrorState(
            title: 'Unable to load sync queue',
            message: state.errorMessage,
            onRetry: () {
              bloc.add(const SyncQueueRequested());
            },
          );
        }

        final canSync = online && !state.isSyncing && state.pendingCount > 0;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Synchronization', style: AppTextStyles.heading2),
                ),
                IconButton(
                  tooltip: 'Refresh queue',
                  onPressed: state.isSyncing
                      ? null
                      : () {
                          bloc.add(const SyncQueueRequested());
                        },
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),

            const Text(
              'Manage locally saved grievances.',
              style: AppTextStyles.bodySmall,
            ),

            const SizedBox(height: 20),

            const ConnectivityBanner(),

            const SizedBox(height: 20),

            // Counts
            Row(
              children: [
                Expanded(
                  child: _CountCard(
                    title: 'Total',
                    count: state.totalCount,
                    color: AppColors.primary,
                    icon: Icons.assignment_outlined,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CountCard(
                    title: 'Pending',
                    count: state.pendingCount,
                    color: AppColors.warning,
                    icon: Icons.schedule_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CountCard(
                    title: 'Synced',
                    count: state.syncedCount,
                    color: AppColors.success,
                    icon: Icons.cloud_done_outlined,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            if (state.isSyncing) ...[
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Synchronizing grievances...',
                      style: AppTextStyles.title,
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: state.totalToSync == 0 ? null : state.progress,
                      minHeight: 8,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${state.processed} of '
                      '${state.totalToSync} processed',
                      style: AppTextStyles.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${state.successful} successful • '
                      '${state.failed} failed',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
            ],

            AppButton(
              title: state.isSyncing ? 'Synchronizing...' : 'Sync Now',
              icon: Icons.sync_rounded,
              isLoading: state.isSyncing,
              onPressed: canSync
                  ? () {
                      bloc.add(SyncRequested(runId: state.runId));
                    }
                  : null,
            ),

            const SizedBox(height: 10),

            Text(
              !online
                  ? 'Connect to a network to synchronize.'
                  : state.pendingCount == 0
                  ? 'No pending grievances.'
                  : 'Mock synchronization — no remote upload.',
              textAlign: TextAlign.center,
              style: AppTextStyles.caption,
            ),

            const SizedBox(height: 28),

            const Text('Grievance Queue', style: AppTextStyles.heading3),

            const SizedBox(height: 12),

            // Status filters
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: SyncFilter.values.map((filter) {
                final selected = state.filter == filter;

                final title = switch (filter) {
                  SyncFilter.all => 'All (${state.totalCount})',
                  SyncFilter.pending => 'Pending (${state.pendingCount})',
                  SyncFilter.synced => 'Synced (${state.syncedCount})',
                };

                return ChoiceChip(
                  label: Text(title),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.textSecondary,
                    fontSize: 12,
                  ),
                  onSelected: state.isSyncing
                      ? null
                      : (_) {
                          bloc.add(SyncFilterChanged(filter));
                        },
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            if (state.filteredRecords.isEmpty)
              AppCard(
                child: AppEmptyState(
                  icon: Icons.inbox_outlined,
                  title: state.records.isEmpty
                      ? 'No grievances yet'
                      : 'No matching grievances',
                  message: state.records.isEmpty
                      ? 'Register a grievance to see it here.'
                      : 'Try selecting another status.',
                ),
              )
            else
              ...state.filteredRecords.map(
                (grievance) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GrievanceQueueCard(
                    grievance: grievance,

                    onTap: () {
                      _showDetails(context, grievance);
                    },

                    onRetry: canSync && !grievance.isSynced
                        ? () {
                            bloc.add(
                              SyncRequested(
                                grievanceId: grievance.id,
                                runId: state.runId,
                              ),
                            );
                          }
                        : null,
                  ),
                ),
              ),

            const SizedBox(height: 24),
          ],
        );
      },
    );
  }

  // Grievance details bottom sheet.
  void _showDetails(BuildContext context, GrievanceEntity grievance) {
    final photoFuture = grievance.photoPath == null
        ? null
        : sl<PhotoStorageService>().resolvePhotoPath(grievance.photoPath!);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Grievance Details',
                    style: AppTextStyles.heading2,
                  ),
                  const SizedBox(height: 20),

                  _detail('Reference ID', grievance.id),
                  _detail('Citizen Name', grievance.citizenName),
                  _detail('Mobile Number', grievance.mobileNumber),
                  _detail('Client', grievance.clientName),
                  _detail('Ward', grievance.wardName),
                  _detail('Issue Category', grievance.categoryName),
                  _detail('Sentiment', grievance.sentiment.name),
                  _detail(
                    'Notes',
                    grievance.notes.isEmpty
                        ? 'No additional notes'
                        : grievance.notes,
                  ),
                  _detail(
                    'Status',
                    grievance.isSynced ? 'Synced' : 'Pending Sync',
                  ),
                  _detail(
                    'Created At',
                    DateFormat('dd MMM yyyy, hh:mm a')
                        .format(grievance.createdAt.toLocal()),
                  ),
                  if (grievance.syncedAt != null)
                    _detail(
                      'Synced At',
                      DateFormat('dd MMM yyyy, hh:mm a')
                          .format(grievance.syncedAt!.toLocal()),
                    ),
                  _detail('Sync Attempts', grievance.syncAttempts.toString()),
                  if (grievance.lastSyncError != null)
                    _detail('Last Sync Error', grievance.lastSyncError!),

                  if (photoFuture != null) ...[
                    const Text('Attached Photo', style: AppTextStyles.title),
                    const SizedBox(height: 12),
                    FutureBuilder<String>(
                      future: photoFuture,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Text('Photo unavailable.');
                        }

                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        return ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(snapshot.data!),
                            height: 220,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Text('Photo unavailable.');
                            },
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                  ],

                  AppButton(
                    title: 'Close',
                    onPressed: () {
                      Navigator.pop(sheetContext);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption),
          const SizedBox(height: 4),
          SelectableText(value, style: AppTextStyles.body),
        ],
      ),
    );
  }
}

class _CountCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final IconData icon;

  const _CountCard({
    required this.title,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$count',
              style: AppTextStyles.heading1.copyWith(color: color),
            ),
          ),
          const SizedBox(height: 4),
          Text(title, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
