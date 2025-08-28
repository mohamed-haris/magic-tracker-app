import 'package:flutter/material.dart';
import 'package:magic_fit/core/theme/app_colors.dart';
import 'package:magic_fit/core/utils/screen_utils.dart';
import 'package:magic_fit/core/utils/date_utils.dart';
import 'package:magic_fit/features/session/domain/entities/training_session.dart';

class SessionCard extends StatelessWidget {
  final List<TrainingSession> sessions;
  final Function(String sessionId) onTap;
  final Function(String sessionId) onDelete;

  const SessionCard({
    super.key,
    required this.sessions,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final firstSession = sessions.first;
    final isMultipleSessions = sessions.length > 1;

    return Card(
      margin: EdgeInsets.only(
        bottom: ScreenUtils.getResponsivePadding(context),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(ScreenUtils.getResponsivePadding(context)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateHelper.formatDate(firstSession.date),
                      style: TextStyle(
                        fontSize: ScreenUtils.getResponsiveFontSize(
                          context,
                          20,
                        ),
                        fontWeight: FontWeight.bold,
                        color: AppColors.cyan,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (isMultipleSessions)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cyan,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${sessions.length} sessions',
                          style: TextStyle(
                            fontSize: ScreenUtils.getResponsiveFontSize(
                              context,
                              12,
                            ),
                            color: AppColors.background,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else
                      Text(
                        DateHelper.formatTime(firstSession.date),
                        style: TextStyle(
                          fontSize: ScreenUtils.getResponsiveFontSize(
                            context,
                            14,
                          ),
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
                Icon(
                  Icons.fitness_center_outlined,
                  color: AppColors.cyan,
                  size: 28,
                ),
              ],
            ),
          ),

          if (!isMultipleSessions) ...[
            Container(
              width: double.infinity,
              margin: EdgeInsets.fromLTRB(
                ScreenUtils.getResponsivePadding(context),
                0,
                ScreenUtils.getResponsivePadding(context),
                ScreenUtils.getResponsivePadding(context),
              ),
              padding: EdgeInsets.all(
                ScreenUtils.getResponsivePadding(context),
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildSummaryStatItem(
                    context,
                    Icons.format_list_numbered_outlined,
                    firstSession.totalSets.toString(),
                    'Sets',
                  ),
                  Container(width: 1, height: 40, color: AppColors.border),
                  _buildSummaryStatItem(
                    context,
                    Icons.repeat,
                    firstSession.totalReps.toString(),
                    'Reps',
                  ),
                  Container(width: 1, height: 40, color: AppColors.border),
                  _buildSummaryStatItem(
                    context,
                    Icons.monitor_weight_outlined,
                    '${firstSession.totalVolume.toStringAsFixed(0)}kg',
                    'Volume',
                  ),
                ],
              ),
            ),
          ],

          ...sessions.asMap().entries.map((entry) {
            final index = entry.key;
            final session = entry.value;
            final isLast = index == sessions.length - 1;

            return Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 0.5),
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onTap(session.id),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(isLast ? 12 : 0),
                    bottomRight: Radius.circular(isLast ? 12 : 0),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(
                      ScreenUtils.getResponsivePadding(context),
                    ),
                    child: Row(
                      children: [
                        if (isMultipleSessions) ...[
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppColors.cyan,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Center(
                              child: Text(
                                '${index + 1}',
                                style: TextStyle(
                                  fontSize: ScreenUtils.getResponsiveFontSize(
                                    context,
                                    14,
                                  ),
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.background,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: ScreenUtils.getResponsivePadding(context),
                          ),
                        ],

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isMultipleSessions
                                    ? 'Session ${index + 1} at ${DateHelper.formatTime(session.date)}'
                                    : _getExercisesList(session),
                                style: TextStyle(
                                  fontSize: ScreenUtils.getResponsiveFontSize(
                                    context,
                                    16,
                                  ),
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              if (isMultipleSessions)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Text(
                                    _getExercisesList(session),
                                    style: TextStyle(
                                      fontSize:
                                          ScreenUtils.getResponsiveFontSize(
                                            context,
                                            14,
                                          ),
                                      color: AppColors.textSecondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              Row(
                                children: [
                                  _buildMiniTag(
                                    context,
                                    '${session.totalSets} sets',
                                  ),
                                  const SizedBox(width: 8),
                                  _buildMiniTag(
                                    context,
                                    '${session.totalReps} reps',
                                  ),
                                  const SizedBox(width: 8),
                                  _buildMiniTag(
                                    context,
                                    '${session.totalVolume.toStringAsFixed(0)}kg',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') {
                              onTap(session.id);
                            } else if (value == 'delete') {
                              onDelete(session.id);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.edit_outlined,
                                    size: 18,
                                    color: AppColors.cyan,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Edit',
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                    color: AppColors.error,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Delete',
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          icon: const Icon(
                            Icons.more_vert,
                            color: AppColors.textSecondary,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSummaryStatItem(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    return Column(
      children: [
        Icon(icon, size: 24, color: AppColors.cyan),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: ScreenUtils.getResponsiveFontSize(context, 18),
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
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

  Widget _buildMiniTag(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: ScreenUtils.getResponsiveFontSize(context, 11),
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  String _getExercisesList(TrainingSession session) {
    final exercises = session.uniqueExercises;
    if (exercises.length <= 2) {
      return exercises.join(' • ');
    } else {
      return '${exercises.take(2).join(' • ')} +${exercises.length - 2} more';
    }
  }
}
