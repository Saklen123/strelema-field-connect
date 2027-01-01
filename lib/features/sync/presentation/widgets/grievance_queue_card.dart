import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';

import '../../../grievance/domain/entities/grievance_entity.dart';

class GrievanceQueueCard extends StatelessWidget {
  final GrievanceEntity grievance;
  final VoidCallback onTap;
  final VoidCallback? onRetry;

  const GrievanceQueueCard({
    super.key,
    required this.grievance,
    required this.onTap,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final synced = grievance.isSynced;

    final color = synced ? AppColors.success : AppColors.warning;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: AppColors.infoLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      grievance.citizenName,
                      style: AppTextStyles.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      DateFormat('dd MMM yyyy, hh:mm a')
                          .format(grievance.createdAt.toLocal()),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  synced ? 'Synced' : 'Pending Sync',
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(),

          Text(grievance.categoryName, style: AppTextStyles.label),

          const SizedBox(height: 6),

          Text(
            '${grievance.clientName} • ${grievance.wardName}',
            style: AppTextStyles.bodySmall,
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              Icon(
                grievance.photoPath != null
                    ? Icons.image_outlined
                    : Icons.notes_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  grievance.photoPath != null
                      ? 'Photo attached'
                      : 'No photo attached',
                  style: AppTextStyles.caption,
                ),
              ),
              const Text('View details', style: AppTextStyles.caption),
              const Icon(Icons.chevron_right_rounded, size: 18),
            ],
          ),

          if (grievance.lastSyncError != null) ...[
            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.errorLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                grievance.lastSyncError!,
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
              ),
            ),
          ],

          if (!synced) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Attempts: ${grievance.syncAttempts}',
                    style: AppTextStyles.caption,
                  ),
                ),
                TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(grievance.syncAttempts > 0 ? 'Retry' : 'Sync'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
