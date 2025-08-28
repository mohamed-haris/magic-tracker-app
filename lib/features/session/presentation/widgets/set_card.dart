import 'package:flutter/material.dart';
import 'package:magic_fit/core/theme/app_colors.dart';
import 'package:magic_fit/core/utils/screen_utils.dart';
import 'package:magic_fit/features/session/domain/entities/exercise_set.dart';

class SetCard extends StatelessWidget {
  final ExerciseSet set;
  final int setNumber;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const SetCard({
    super.key,
    required this.set,
    required this.setNumber,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(
        bottom: ScreenUtils.getResponsivePadding(context),
      ),
      child: Container(
        padding: EdgeInsets.all(ScreenUtils.getResponsivePadding(context)),
        child: Row(
          children: [
            _buildSetNumber(context),
            SizedBox(width: ScreenUtils.getResponsivePadding(context)),
            Expanded(child: _buildSetDetails(context)),
            _buildActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSetNumber(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.cyan,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          setNumber.toString(),
          style: TextStyle(
            fontSize: ScreenUtils.getResponsiveFontSize(context, 16),
            fontWeight: FontWeight.bold,
            color: AppColors.background,
          ),
        ),
      ),
    );
  }

  Widget _buildSetDetails(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          set.exercise,
          style: TextStyle(
            fontSize: ScreenUtils.getResponsiveFontSize(context, 16),
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: ScreenUtils.getHeight(context) * 0.005),
        Row(
          children: [
            _buildDetailChip(context, '${set.weight}kg', AppColors.cyan),
            const SizedBox(width: 8),
            _buildDetailChip(
              context,
              '${set.repetitions} reps',
              AppColors.cyanLight,
            ),
          ],
        ),
        SizedBox(height: ScreenUtils.getHeight(context) * 0.005),
        Text(
          'Volume: ${set.volume.toStringAsFixed(1)}kg',
          style: TextStyle(
            fontSize: ScreenUtils.getResponsiveFontSize(context, 12),
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailChip(BuildContext context, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: ScreenUtils.getResponsiveFontSize(context, 12),
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Column(
      children: [
        IconButton(
          onPressed: onEdit,
          icon: const Icon(Icons.edit, color: AppColors.cyan, size: 20),
          tooltip: 'Edit set',
        ),
        IconButton(
          onPressed: onDelete,
          icon: const Icon(Icons.delete, color: AppColors.error, size: 20),
          tooltip: 'Delete set',
        ),
      ],
    );
  }
}
