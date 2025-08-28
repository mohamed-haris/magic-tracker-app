import 'package:flutter/material.dart';
import 'package:magic_fit/core/theme/app_colors.dart';
import 'package:magic_fit/core/utils/date_utils.dart';
import 'package:magic_fit/core/utils/screen_utils.dart';
import 'package:magic_fit/features/session/domain/entities/exercise_set.dart';

class SessionSummary extends StatelessWidget {
  final List<ExerciseSet> sets;
  final DateTime date;

  const SessionSummary({super.key, required this.sets, required this.date});

  @override
  Widget build(BuildContext context) {
    if (sets.isEmpty) {
      return const SizedBox.shrink();
    }

    final totalSets = sets.length;
    final totalReps = sets.fold(0, (sum, set) => sum + set.repetitions);
    final totalVolume = sets.fold(0.0, (sum, set) => sum + set.volume);

    return Container(
      margin: EdgeInsets.all(ScreenUtils.getResponsivePadding(context)),
      padding: EdgeInsets.all(ScreenUtils.getResponsivePadding(context)),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.fitness_center, color: AppColors.cyan),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Training Session',
                    style: TextStyle(
                      fontSize: ScreenUtils.getResponsiveFontSize(context, 18),
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    DateHelper.formatTime(date),
                    style: TextStyle(
                      fontSize: ScreenUtils.getResponsiveFontSize(context, 14),
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: ScreenUtils.getHeight(context) * 0.02),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatItem(context, totalSets.toString(), 'Sets'),
              _buildStatItem(context, totalReps.toString(), 'Reps'),
              _buildStatItem(
                context,
                '${totalVolume.toStringAsFixed(0)}kg',
                'Volume',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: ScreenUtils.getResponsiveFontSize(context, 20),
            fontWeight: FontWeight.bold,
            color: AppColors.cyan,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: ScreenUtils.getResponsiveFontSize(context, 12),
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
