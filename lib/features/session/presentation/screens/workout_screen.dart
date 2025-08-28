import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:magic_fit/core/theme/app_colors.dart';
import 'package:magic_fit/core/utils/screen_utils.dart';
import 'package:magic_fit/features/session/domain/entities/exercise_set.dart';
import 'package:magic_fit/features/session/domain/entities/training_session.dart';
import 'package:magic_fit/features/session/presentation/providers/session_provider.dart';
import 'package:magic_fit/features/session/presentation/widgets/add_set_form.dart';
import 'package:magic_fit/features/session/presentation/widgets/session_summary.dart';
import 'package:magic_fit/features/session/presentation/widgets/set_card.dart';
import 'package:uuid/uuid.dart';

class WorkoutScreen extends ConsumerStatefulWidget {
  final String? sessionId;

  const WorkoutScreen({super.key, this.sessionId});

  @override
  ConsumerState<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends ConsumerState<WorkoutScreen> {
  List<ExerciseSet> currentSets = [];
  DateTime sessionDate = DateTime.now();
  bool isLoading = false;
  bool isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!isInitialized) {
      if (widget.sessionId != null) {
        _loadExistingSession();
      }
      isInitialized = true;
    }
  }

  Future<void> _loadExistingSession() async {
    setState(() => isLoading = true);

    try {
      final repository = ref.read(sessionRepositoryProvider);
      final session = await repository.getSessionById(widget.sessionId!);

      if (session != null && mounted) {
        setState(() {
          currentSets = List.from(session.sets);
          sessionDate = session.date;
        });
      }
    } catch (e) {
      if (mounted) {
        _showMessage('Failed to load session');
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  bool get isEditMode => widget.sessionId != null;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          SessionSummary(sets: currentSets, date: sessionDate),
          Expanded(
            child: currentSets.isEmpty
                ? _buildEmptyState(context)
                : _buildSetsList(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag:
            "session_screen_fab_${widget.sessionId ?? 'new'}_${DateTime.now().millisecondsSinceEpoch}",
        onPressed: _showAddSetForm,
        icon: const Icon(Icons.add),
        label: Text(currentSets.isEmpty ? 'Add First Set' : 'Add Set'),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(isEditMode ? 'Edit Session' : 'New Session'),
      actions: [
        if (currentSets.isNotEmpty)
          TextButton(
            onPressed: isLoading ? null : _saveSession,
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(ScreenUtils.getResponsivePadding(context)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_circle_outline,
              size: ScreenUtils.getWidth(context) * 0.2,
              color: AppColors.cyan,
            ),
            SizedBox(height: ScreenUtils.getHeight(context) * 0.03),
            Text(
              'Ready to start?',
              style: TextStyle(
                fontSize: ScreenUtils.getResponsiveFontSize(context, 20),
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: ScreenUtils.getHeight(context) * 0.02),
            Text(
              'Add your first set to begin\ntracking your session',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: ScreenUtils.getResponsiveFontSize(context, 16),
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSetsList(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.all(ScreenUtils.getResponsivePadding(context)),
      itemCount: currentSets.length,
      itemBuilder: (context, index) {
        final exerciseSet = currentSets[index];
        return SetCard(
          set: exerciseSet,
          setNumber: index + 1,
          onEdit: () => _editSet(index),
          onDelete: () => _deleteSet(index),
        );
      },
    );
  }

  void _showAddSetForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      isDismissible: true,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: AddSetForm(
          onSave: (set) {
            setState(() {
              currentSets.add(set);
            });
            _showMessage('Set added');
          },
        ),
      ),
    );
  }

  void _editSet(int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: AddSetForm(
          existingSet: currentSets[index],
          onSave: (set) {
            setState(() {
              currentSets[index] = set;
            });
            _showMessage('Set updated');
          },
        ),
      ),
    );
  }

  void _deleteSet(int index) {
    setState(() {
      currentSets.removeAt(index);
    });
    _showMessage('Set removed');
  }

  Future<void> _saveSession() async {
    if (currentSets.isEmpty) {
      _showMessage('Add at least one set before saving');
      return;
    }

    setState(() => isLoading = true);

    try {
      final session = TrainingSession(
        id: widget.sessionId ?? const Uuid().v4(),
        date: sessionDate,
        sets: currentSets,
      );

      final notifier = ref.read(sessionsProvider.notifier);

      if (isEditMode) {
        await notifier.updateSession(session);
        _showMessage('Session updated');
      } else {
        await notifier.addSession(session);
        _showMessage('Session saved');
      }

      if (mounted) {
        context.pop();
      }
    } catch (e) {
      _showMessage('Failed to save session');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void _showMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }
}
