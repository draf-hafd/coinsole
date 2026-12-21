import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_text_style.dart';
import 'package:coinsole/features/chart/presentation/screens/widgets/chart_range_dropdown.dart';

const double chartMargin = 22;

class ChartHeader extends StatelessWidget {
  const ChartHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: chartMargin),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Chart',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.screenTitle.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const ChartRangeDropdown(),
          ],
        ),
      ),
    );
  }
}
