import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

import '../../domain/entities/grievance_entity.dart';

class SentimentSelector extends StatelessWidget {
  final CitizenSentiment selected;
  final ValueChanged<CitizenSentiment>? onChanged;

  const SentimentSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildItem(
            sentiment: CitizenSentiment.positive,
            title: 'Positive',
            icon: Icons.sentiment_satisfied_alt,
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildItem(
            sentiment: CitizenSentiment.neutral,
            title: 'Neutral',
            icon: Icons.sentiment_neutral,
            color: AppColors.warning,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildItem(
            sentiment: CitizenSentiment.negative,
            title: 'Negative',
            icon: Icons.sentiment_dissatisfied,
            color: AppColors.error,
          ),
        ),
      ],
    );
  }

  Widget _buildItem({
    required CitizenSentiment sentiment,
    required String title,
    required IconData icon,
    required Color color,
  }) {
    final isSelected = selected == sentiment;

    return Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onChanged == null ? null : () => onChanged!(sentiment),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
            decoration: BoxDecoration(
              color: isSelected ? color.withAlpha(20) : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? color : AppColors.border,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Column(
              children: [
                Icon(icon, color: color, size: 32),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
