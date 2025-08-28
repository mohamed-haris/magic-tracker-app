import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:magic_fit/core/theme/app_colors.dart';
import 'package:magic_fit/core/utils/screen_utils.dart';
import 'package:magic_fit/core/services/onboarding_service.dart';
import 'package:magic_fit/core/widgets/onboarding_overlay.dart';
import 'package:magic_fit/features/session/domain/entities/training_session.dart';
import 'package:magic_fit/features/session/presentation/providers/session_provider.dart';
import 'package:magic_fit/features/session/presentation/widgets/empty_sessions_widget.dart';
import 'package:magic_fit/features/session/presentation/widgets/session_card.dart';

class WorkoutListScreen extends ConsumerStatefulWidget {
  const WorkoutListScreen({super.key});

  @override
  ConsumerState<WorkoutListScreen> createState() => _WorkoutListScreenState();
}

class _WorkoutListScreenState extends ConsumerState<WorkoutListScreen> {
  final GlobalKey _fabKey = GlobalKey();
  final GlobalKey _menuKey = GlobalKey();
  final GlobalKey _appBarKey = GlobalKey();
  bool _showOnboarding = false;

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
  }

  void _checkOnboarding() async {
    final hasSeenOnboarding = await OnboardingService.hasSeenOnboarding();
    if (!hasSeenOnboarding && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _showOnboarding = true;
          });
        }
      });
    }
  }

  void _completeOnboarding() async {
    await OnboardingService.markOnboardingComplete();
    if (mounted) {
      setState(() {
        _showOnboarding = false;
      });
    }
  }

  List<OnboardingStep> _getOnboardingSteps() {
    return [
      OnboardingStep(
        targetKey: _appBarKey,
        title: 'Welcome to MAGIC Fitness',
        description:
            'This is your fitness tracking dashboard where you can view all your training sessions.',
      ),
      OnboardingStep(
        targetKey: _fabKey,
        title: 'Start a New Session',
        description:
            'Tap this button to begin a new training session. You can add exercises, sets, weights, and reps.',
      ),
      OnboardingStep(
        targetKey: _menuKey,
        title: 'Additional Options',
        description:
            'Access extra features like clearing all data or restarting this tour.',
      ),
    ];
  }

  String _getDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final sessionsAsync = ref.watch(sessionsProvider);

    final mainContent = Scaffold(
      appBar: AppBar(
        key: _appBarKey,
        title: const Text('MAGIC Fitness'),
        actions: [
          IconButton(
            key: _menuKey,
            icon: const Icon(Icons.more_vert),
            onPressed: () => _showMenu(context, ref),
          ),
        ],
      ),
      body: sessionsAsync.when(
        data: (sessions) => sessions.isEmpty
            ? const EmptySessionsWidget()
            : _buildSessionsList(context, sessions, ref),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _buildErrorWidget(context, ref),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: _fabKey,
        heroTag: "session_list_fab",
        onPressed: () => context.push('/session'),
        icon: const Icon(Icons.add),
        label: const Text('Start Session'),
      ),
    );

    if (_showOnboarding) {
      return OnboardingOverlay(
        steps: _getOnboardingSteps(),
        onComplete: _completeOnboarding,
        child: mainContent,
      );
    }

    return mainContent;
  }

  Widget _buildSessionsList(
    BuildContext context,
    List<TrainingSession> sessions,
    WidgetRef ref,
  ) {
    final Map<String, List<TrainingSession>> groupedSessions = {};

    for (final session in sessions) {
      final dateKey = _getDateKey(session.date);
      groupedSessions.putIfAbsent(dateKey, () => []).add(session);
    }

    final sortedEntries = groupedSessions.entries.toList()
      ..sort((a, b) => b.value.first.date.compareTo(a.value.first.date));

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(sessionsProvider);
      },
      child: ListView.builder(
        padding: EdgeInsets.all(ScreenUtils.getResponsivePadding(context)),
        itemCount: sortedEntries.length,
        itemBuilder: (context, index) {
          final entry = sortedEntries[index];
          final daySessions = entry.value;
          daySessions.sort((a, b) => a.date.compareTo(b.date));

          return SessionCard(
            sessions: daySessions,
            onTap: (sessionId) => context.push('/session/$sessionId'),
            onDelete: (sessionId) => _confirmDelete(context, ref, sessionId),
          );
        },
      ),
    );
  }

  Widget _buildErrorWidget(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: AppColors.error),
          SizedBox(height: ScreenUtils.getHeight(context) * 0.02),
          const Text(
            'Something went wrong',
            style: TextStyle(fontSize: 18, color: AppColors.textPrimary),
          ),
          SizedBox(height: ScreenUtils.getHeight(context) * 0.02),
          ElevatedButton(
            onPressed: () => ref.invalidate(sessionsProvider),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  void _showMenu(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(ScreenUtils.getResponsivePadding(context)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.help_outline, color: AppColors.cyan),
              title: const Text(
                'Show Tour Again',
                style: TextStyle(color: AppColors.textPrimary),
              ),
              onTap: () {
                Navigator.pop(context);
                if (mounted) {
                  OnboardingService.resetOnboarding();
                  setState(() {
                    _showOnboarding = true;
                  });
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.clear_all, color: AppColors.error),
              title: const Text(
                'Clear All Data',
                style: TextStyle(color: AppColors.textPrimary),
              ),
              onTap: () {
                Navigator.pop(context);
                _confirmClearData(context, ref);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String sessionId,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Delete Session',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: const Text(
          'Are you sure you want to delete this training session?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true && mounted) {
      await ref.read(sessionsProvider.notifier).deleteSession(sessionId);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Session deleted')));
      }
    }
  }

  Future<void> _confirmClearData(BuildContext context, WidgetRef ref) async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Clear All Data',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: const Text(
          'This will delete all training sessions. This action cannot be undone.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (shouldClear == true && mounted) {
      await ref.read(sessionsProvider.notifier).clearAllData();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('All data cleared')));
      }
    }
  }
}
