import 'package:flutter/material.dart';
import 'package:magic_fit/core/theme/app_colors.dart';
import 'package:magic_fit/core/utils/screen_utils.dart';

class EmptySessionsWidget extends StatelessWidget {
  const EmptySessionsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(ScreenUtils.getResponsivePadding(context)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.fitness_center_outlined,
              size: ScreenUtils.getWidth(context) * 0.3,
              color: AppColors.textSecondary,
            ),
            SizedBox(height: ScreenUtils.getHeight(context) * 0.05),
            Text(
              'Ready to train?',
              style: TextStyle(
                fontSize: ScreenUtils.getResponsiveFontSize(context, 24),
                fontWeight: FontWeight.bold,
                color: AppColors.cyan,
              ),
            ),
            SizedBox(height: ScreenUtils.getHeight(context) * 0.02),
            Text(
              'Start your first training session\nand track your progress',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: ScreenUtils.getResponsiveFontSize(context, 16),
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: ScreenUtils.getHeight(context) * 0.05),
            Container(
              padding: EdgeInsets.all(
                ScreenUtils.getResponsivePadding(context),
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lightbulb_outline,
                    color: AppColors.textPrimary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Track every set for best results',
                    style: TextStyle(
                      fontSize: ScreenUtils.getResponsiveFontSize(context, 14),
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
