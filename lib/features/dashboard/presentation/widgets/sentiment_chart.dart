import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';

class SentimentChart extends StatelessWidget {
  final double positive;
  final double neutral;
  final double negative;

  const SentimentChart({
    super.key,
    required this.positive,
    required this.neutral,
    required this.negative,
  });

  @override
  Widget build(BuildContext context) {
    final total = positive + neutral + negative;

    if (total <= 0) {
      return const AppCard(
        child: Center(
          child: Text(
            'No sentiment data available',
            style: AppTextStyles.bodySmall,
          ),
        ),
      );
    }

    return AppCard(
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    centerSpaceRadius: 58,
                    sectionsSpace: 3,
                    startDegreeOffset: -90,
                    pieTouchData: PieTouchData(enabled: false),
                    sections: [
                      if (positive > 0)
                        _buildSection(positive, AppColors.positive),
                      if (neutral > 0)
                        _buildSection(neutral, AppColors.neutral),
                      if (negative > 0)
                        _buildSection(negative, AppColors.negative),
                    ],
                  ),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeInOut,
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${positive.toStringAsFixed(0)}%',
                      style: AppTextStyles.heading1.copyWith(
                        color: AppColors.success,
                      ),
                    ),
                    const Text('Positive', style: AppTextStyles.bodySmall),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _LegendItem(
            title: 'Positive',
            value: positive,
            color: AppColors.positive,
          ),
          const SizedBox(height: 12),
          _LegendItem(
            title: 'Neutral',
            value: neutral,
            color: AppColors.neutral,
          ),
          const SizedBox(height: 12),
          _LegendItem(
            title: 'Negative',
            value: negative,
            color: AppColors.negative,
          ),
        ],
      ),
    );
  }

  PieChartSectionData _buildSection(double value, Color color) {
    return PieChartSectionData(
      value: value,
      color: color,
      radius: 26,
      showTitle: false,
    );
  }
}

class _LegendItem extends StatelessWidget {
  final String title;
  final double value;
  final Color color;

  const _LegendItem({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 12,
          width: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(title, style: AppTextStyles.body)),
        Text(
          '${value.toStringAsFixed(0)}%',
          style: AppTextStyles.title.copyWith(color: color),
        ),
      ],
    );
  }
}
