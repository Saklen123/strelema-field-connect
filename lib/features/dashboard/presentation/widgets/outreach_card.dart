import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';

class OutreachCard extends StatelessWidget {
  final double outreach;
  final double resolutionRate;

  const OutreachCard({
    super.key,
    required this.outreach,
    required this.resolutionRate,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          _ProgressItem(
            title: 'Voter Outreach',
            percentage: outreach,
            color: AppColors.primary,
            icon: Icons.groups_outlined,
          ),
          const SizedBox(height: 24),
          _ProgressItem(
            title: 'Grievance Resolution',
            percentage: resolutionRate,
            color: AppColors.success,
            icon: Icons.task_alt_rounded,
          ),
        ],
      ),
    );
  }
}

class _ProgressItem extends StatelessWidget {
  final String title;
  final double percentage;
  final Color color;
  final IconData icon;

  const _ProgressItem({
    required this.title,
    required this.percentage,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final safePercentage = percentage.clamp(0.0, 100.0).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: AppTextStyles.label)),
            Text(
              '${safePercentage.toStringAsFixed(1)}%',
              style: AppTextStyles.title.copyWith(color: color),
            ),
          ],
        ),
        const SizedBox(height: 14),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: safePercentage / 100),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 10,
                color: color,
                backgroundColor: AppColors.border,
              ),
            );
          },
        ),
      ],
    );
  }
}
