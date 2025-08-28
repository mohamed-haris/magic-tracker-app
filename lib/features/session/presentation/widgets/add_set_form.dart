import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:magic_fit/core/constants/exercises.dart';
import 'package:magic_fit/core/theme/app_colors.dart';
import 'package:magic_fit/core/utils/screen_utils.dart';
import 'package:magic_fit/features/session/domain/entities/exercise_set.dart';
import 'package:uuid/uuid.dart';

class AddSetForm extends StatefulWidget {
  final ExerciseSet? existingSet;
  final Function(ExerciseSet) onSave;

  const AddSetForm({super.key, this.existingSet, required this.onSave});

  @override
  State<AddSetForm> createState() => _AddSetFormState();
}

class _AddSetFormState extends State<AddSetForm> {
  final formKey = GlobalKey<FormState>();
  final weightController = TextEditingController();
  final repsController = TextEditingController();

  String selectedExercise = Exercises.all.first;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingSet != null) {
      final set = widget.existingSet!;
      selectedExercise = set.exercise;
      weightController.text = set.weight.toString();
      repsController.text = set.repetitions.toString();
    }
  }

  @override
  void dispose() {
    weightController.dispose();
    repsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: ScreenUtils.getHeight(context) * 0.9,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHandle(context),
          _buildHeader(context),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(
                ScreenUtils.getResponsivePadding(context),
              ),
              child: Form(
                key: formKey,
                child: Column(
                  children: [
                    _buildExerciseDropdown(context),
                    SizedBox(height: ScreenUtils.getHeight(context) * 0.03),
                    Row(
                      children: [
                        Expanded(child: _buildWeightField(context)),
                        SizedBox(
                          width: ScreenUtils.getResponsivePadding(context),
                        ),
                        Expanded(child: _buildRepsField(context)),
                      ],
                    ),
                    SizedBox(height: ScreenUtils.getHeight(context) * 0.02),
                    _buildVolumeDisplay(context),
                    SizedBox(height: ScreenUtils.getHeight(context) * 0.04),
                    _buildActionButtons(context),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHandle(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: AppColors.textSecondary,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(ScreenUtils.getResponsivePadding(context)),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cyanSemi,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.fitness_center,
              size: 32,
              color: AppColors.cyan,
            ),
          ),
          SizedBox(height: ScreenUtils.getHeight(context) * 0.02),
          Text(
            widget.existingSet != null ? 'Edit Set' : 'Add New Set',
            style: TextStyle(
              fontSize: ScreenUtils.getResponsiveFontSize(context, 24),
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: ScreenUtils.getHeight(context) * 0.01),
          Text(
            widget.existingSet != null
                ? 'Update the details for your set'
                : 'Fill in the details for your new set',
            style: TextStyle(
              fontSize: ScreenUtils.getResponsiveFontSize(context, 16),
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseDropdown(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Exercise',
          style: TextStyle(
            fontSize: ScreenUtils.getResponsiveFontSize(context, 16),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: ScreenUtils.getHeight(context) * 0.01),
        DropdownButtonFormField<String>(
          initialValue: selectedExercise,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.fitness_center, color: AppColors.cyan),
          ),
          style: TextStyle(
            fontSize: ScreenUtils.getResponsiveFontSize(context, 16),
            color: AppColors.textPrimary,
          ),
          dropdownColor: AppColors.surface,
          items: Exercises.all.map((exercise) {
            return DropdownMenuItem(value: exercise, child: Text(exercise));
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                selectedExercise = value;
              });
            }
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select an exercise';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildWeightField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Weight',
          style: TextStyle(
            fontSize: ScreenUtils.getResponsiveFontSize(context, 16),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: ScreenUtils.getHeight(context) * 0.01),
        TextFormField(
          controller: weightController,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.monitor_weight, color: AppColors.cyan),
            suffixText: 'kg',
            hintText: '0.0',
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
          ],
          style: TextStyle(
            fontSize: ScreenUtils.getResponsiveFontSize(context, 16),
            color: AppColors.textPrimary,
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Required';
            }
            final weight = double.tryParse(value);
            if (weight == null || weight <= 0) {
              return 'Invalid weight';
            }
            return null;
          },
          onChanged: (value) => setState(() {}),
        ),
      ],
    );
  }

  Widget _buildRepsField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Repetitions',
          style: TextStyle(
            fontSize: ScreenUtils.getResponsiveFontSize(context, 16),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: ScreenUtils.getHeight(context) * 0.01),
        TextFormField(
          controller: repsController,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.repeat, color: AppColors.cyan),
            suffixText: 'reps',
            hintText: '0',
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: TextStyle(
            fontSize: ScreenUtils.getResponsiveFontSize(context, 16),
            color: AppColors.textPrimary,
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Required';
            }
            final reps = int.tryParse(value);
            if (reps == null || reps <= 0) {
              return 'Invalid reps';
            }
            return null;
          },
          onChanged: (value) => setState(() {}),
        ),
      ],
    );
  }

  Widget _buildVolumeDisplay(BuildContext context) {
    final weight = double.tryParse(weightController.text) ?? 0;
    final reps = int.tryParse(repsController.text) ?? 0;
    final volume = weight * reps;

    if (volume <= 0) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(ScreenUtils.getResponsivePadding(context)),
      decoration: BoxDecoration(
        color: AppColors.cyanSemi,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cyanSemi),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.calculate, color: AppColors.cyan, size: 20),
          const SizedBox(width: 8),
          Text(
            'Volume: ',
            style: TextStyle(
              fontSize: ScreenUtils.getResponsiveFontSize(context, 16),
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            '${volume.toStringAsFixed(1)}kg',
            style: TextStyle(
              fontSize: ScreenUtils.getResponsiveFontSize(context, 16),
              fontWeight: FontWeight.bold,
              color: AppColors.cyan,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextButton(
            onPressed: isSaving ? null : () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontSize: ScreenUtils.getResponsiveFontSize(context, 16),
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
        SizedBox(width: ScreenUtils.getResponsivePadding(context)),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: isSaving ? null : _saveSet,
            child: isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        widget.existingSet != null ? Icons.check : Icons.add,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.existingSet != null ? 'Update Set' : 'Add Set',
                        style: TextStyle(
                          fontSize: ScreenUtils.getResponsiveFontSize(
                            context,
                            16,
                          ),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  void _saveSet() {
    if (!formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    try {
      final weight = double.parse(weightController.text);
      final reps = int.parse(repsController.text);

      final exerciseSet = ExerciseSet(
        id: widget.existingSet?.id ?? const Uuid().v4(),
        exercise: selectedExercise,
        weight: weight,
        repetitions: reps,
      );

      widget.onSave(exerciseSet);
      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Invalid input values')));
      }
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }
}
