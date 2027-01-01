import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';

import '../../domain/entities/ward_entity.dart';

class WardSummaryCard extends StatelessWidget {
  final WardEntity ward;

  const WardSummaryCard({super.key, required this.ward});

  @override
  Widget build(BuildContext context) {
    final outreachColor = ward.outreach >= 75
        ? AppColors.success
        : AppColors.warning;

    return AppCard(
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
                  Icons.location_city_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ward.name, style: AppTextStyles.title),
                    const SizedBox(height: 4),
                    Text(ward.area, style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: outreachColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${ward.outreach.toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: outreachColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _WardMetric(
                  title: 'Voters',
                  value: NumberFormat.decimalPattern('en_IN')
                      .format(ward.totalVoters),
                  color: AppColors.primary,
                ),
              ),
              Expanded(
                child: _WardMetric(
                  title: 'Resolved',
                  value: '${ward.resolved}',
                  color: AppColors.success,
                ),
              ),
              Expanded(
                child: _WardMetric(
                  title: 'Pending',
                  value: '${ward.pending}',
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text('Voter Outreach', style: AppTextStyles.caption),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (ward.outreach / 100).clamp(0.0, 1.0).toDouble(),
              minHeight: 6,
              color: outreachColor,
              backgroundColor: AppColors.border,
            ),
          ),
        ],
      ),
    );
  }
}

class _WardMetric extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _WardMetric({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: AppTextStyles.heading3.copyWith(color: color),
          ),
        ),
        const SizedBox(height: 4),
        Text(title, style: AppTextStyles.caption),
      ],
    );
  }
}
