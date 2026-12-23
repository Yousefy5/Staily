import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:staily_app/ui/theme/app_colors.dart';
import 'package:staily_app/ui/theme/app_spacing.dart';

/// A donut chart of counts per category, with a legend that gives the numbers.
class CategoryChart extends StatelessWidget {
  static const _palette = [
    AppColors.progressFill,
    AppColors.successLight,
    AppColors.textSecLight,
    AppColors.accentDark,
    AppColors.successDark,
    AppColors.mutedIcon,
    AppColors.borderLight,
  ];

  final Map<String, int> counts;

  const CategoryChart({super.key, required this.counts});

  @override
  Widget build(BuildContext context) {
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    Color colorOf(int i) => _palette[i % _palette.length];

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PieChart(
            PieChartData(
              centerSpaceRadius: 48,
              sectionsSpace: 2,
              sections: [
                for (var i = 0; i < entries.length; i++)
                  PieChartSectionData(
                    value: entries[i].value.toDouble(),
                    color: colorOf(i),
                    radius: 36,
                    showTitle: false,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s12),
        Wrap(
          spacing: AppSpacing.s16,
          runSpacing: AppSpacing.s8,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < entries.length; i++)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 12, color: colorOf(i)),
                  const SizedBox(width: AppSpacing.s4),
                  Text('${entries[i].key} (${entries[i].value})'),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
