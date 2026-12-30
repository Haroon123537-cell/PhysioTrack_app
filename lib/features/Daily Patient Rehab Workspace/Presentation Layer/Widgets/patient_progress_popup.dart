import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:provider/provider.dart';

import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';

import 'package:physiotrack_app/features/Routine Assignment Engine/Domain Layer/Entities/rehab_plan.dart';

import '../../Domain Layer/Entities/patient_activity_entity.dart';
import '../Providers/patient_activity_provider.dart';

class SendTodayProgressPopup extends StatefulWidget {
  final List<RehabPlan> plans;

  const SendTodayProgressPopup({super.key, required this.plans});

  @override
  State<SendTodayProgressPopup> createState() => _SendTodayProgressPopupState();
}

class _SendTodayProgressPopupState extends State<SendTodayProgressPopup> {
  final Map<String, bool> _completed = {};
  final Map<String, ExerciseDifficulty> _difficulty = {};
  final Map<String, int> _painScores = {};

  late final List<MapEntry<RehabPlan, PlanExercise>> _todaysExercises;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();

    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    final today = weekdays[DateTime.now().weekday - 1];

    _todaysExercises = [];

    for (final plan in widget.plans) {
      if (plan.status.toLowerCase() != 'active') continue;

      for (final exercise in plan.exercises) {
        if (exercise.scheduledDays.contains(today)) {
          _todaysExercises.add(MapEntry(plan, exercise));

          final key = '${plan.id}_${exercise.exerciseId}';

          _completed[key] = false;
          _difficulty[key] = ExerciseDifficulty.easy;
          _painScores[key] = 1;
        }
      }
    }
  }

  Widget _buildExerciseName(PlanExercise exercise, String key) {
    return Row(
      children: [
        Checkbox(
          value: _completed[key] ?? false,
          activeColor: AppColors.primaryColor,
          onChanged: (value) {
            setState(() {
              _completed[key] = value ?? false;
            });
          },
        ),
        Expanded(
          child: ResponsiveText(
            text: exercise.name,
            type: AppTextType.cardTitle,
          ),
        ),
      ],
    );
  }

  Widget _buildDifficulty(String key) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.bar_chart, color: AppColors.primaryColor, size: 20),
            const SizedBox(width: 6),
            ResponsiveText(text: 'Difficulty', type: AppTextType.body),
          ],
        ),
        ResponsiveGap(
          mobile: AppSpacing.mobileVerySmallSpace,
          tablet: AppSpacing.tabletVerySmallSpace,
          web: AppSpacing.webVerySmallSpace,
        ),
        Row(
          children: [
            _difficultyButton(key, ExerciseDifficulty.easy, 'Easy'),
            _difficultyButton(key, ExerciseDifficulty.medium, 'Medium'),
            _difficultyButton(key, ExerciseDifficulty.hard, 'Hard'),
          ],
        ),
      ],
    );
  }

  Widget _difficultyButton(String key, ExerciseDifficulty value, String label) {
    final selected = _difficulty[key] == value;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: OutlinedButton(
          onPressed: () {
            setState(() {
              _difficulty[key] = value;
            });
          },
          style: OutlinedButton.styleFrom(
            backgroundColor: selected
                ? AppColors.primaryColor
                : AppColors.surfaceColor,
            foregroundColor: selected
                ? AppColors.surfaceColor
                : AppColors.textColor,
            side: BorderSide(
              color: selected ? AppColors.primaryColor : AppColors.borderColor,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(0, 40),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: ResponsiveText(text: label, type: AppTextType.label),
        ),
      ),
    );
  }

  Widget _buildPainScore(String key) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.favorite, color: AppColors.primaryColor, size: 20),
            const SizedBox(width: 6),
            const Flexible(
              child: ResponsiveText(
                text: 'Pain Level (1–10)',
                type: AppTextType.body,
              ),
            ),
          ],
        ),
        ResponsiveGap(
          mobile: AppSpacing.mobileVerySmallSpace,
          tablet: AppSpacing.tabletVerySmallSpace,
          web: AppSpacing.webVerySmallSpace,
        ),
        Row(
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  final current = _painScores[key] ?? 1;
                  if (current > 1) {
                    _painScores[key] = current - 1;
                  }
                });
              },
              icon: const Icon(Icons.remove),
              style: IconButton.styleFrom(
                side: BorderSide(color: AppColors.borderColor),
              ),
            ),
            Expanded(
              child: Center(
                child: Text(
                  '${_painScores[key] ?? 1}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  final current = _painScores[key] ?? 1;
                  if (current < 10) {
                    _painScores[key] = current + 1;
                  }
                });
              },
              icon: const Icon(Icons.add),
              style: IconButton.styleFrom(
                side: BorderSide(color: AppColors.borderColor),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExerciseRow(
    RehabPlan plan,
    PlanExercise exercise,
    bool compact,
  ) {
    final key = '${plan.id}_${exercise.exerciseId}';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        border: Border.all(color: AppColors.borderColor),
        borderRadius: BorderRadius.circular(14),
      ),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildExerciseName(exercise, key),
                const Divider(),
                _buildDifficulty(key),
                ResponsiveGap(
                  mobile: AppSpacing.mobileSmallSpace,
                  tablet: AppSpacing.tabletSmallSpace,
                  web: AppSpacing.webSmallSpace,
                ),
                _buildPainScore(key),
              ],
            )
          : Row(
              children: [
                Expanded(flex: 3, child: _buildExerciseName(exercise, key)),
                Container(width: 1, height: 75, color: AppColors.borderColor),
                const SizedBox(width: 12),
                Expanded(flex: 4, child: _buildDifficulty(key)),
                const SizedBox(width: 12),
                Container(width: 1, height: 75, color: AppColors.borderColor),
                const SizedBox(width: 12),
                Expanded(flex: 3, child: _buildPainScore(key)),
              ],
            ),
    );
  }

  Future<void> _submitProgress() async {
    // Prevent multiple taps while submission is running.
    if (_isSubmitting) return;

    // Get selected completed exercises.
    final selected = _todaysExercises.where((item) {
      final key = '${item.key.id}_${item.value.exerciseId}';
      return _completed[key] == true;
    }).toList();

    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.secondaryColor,
          content: ResponsiveText(
            text: 'Please select at least one completed exercise.',
            type: AppTextType.body,
            customStyle: TextStyle(color: AppColors.surfaceColor),
          ),
        ),
      );
      return;
    }

    final patientId = FirebaseAuth.instance.currentUser?.uid;

    if (patientId == null) return;

    // CHECK BEFORE SAVING ANYTHING.
    final activityProvider = context.read<PatientActivityProvider>();
    final now = DateTime.now();

    final alreadySubmittedToday = activityProvider.patientActivities.any((
      activity,
    ) {
      return activity.patientId == patientId &&
          activity.isCompleted &&
          activity.completedAt.year == now.year &&
          activity.completedAt.month == now.month &&
          activity.completedAt.day == now.day;
    });

    if (alreadySubmittedToday) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.secondaryColor,
          content: ResponsiveText(
            text: 'You have already submitted your progress for today.',
            type: AppTextType.body,
            customStyle: TextStyle(color: AppColors.surfaceColor),
          ),
        ),
      );
      return;
    }

    // Prepare activities only after passing the duplicate check.
    final activities = selected.map((item) {
      final plan = item.key;
      final exercise = item.value;
      final key = '${plan.id}_${exercise.exerciseId}';

      return PatientActivityEntity(
        id: '',
        patientId: patientId,
        physiotherapistId: plan.physiotherapistId,
        rehabPlanId: plan.id,
        exerciseId: exercise.exerciseId,
        exerciseName: exercise.name,
        isCompleted: true,
        completedAt: DateTime.now(),
        difficulty: _difficulty[key]!,
        painScore: _painScores[key]!,
      );
    }).toList();

    setState(() {
      _isSubmitting = true;
    });

    final success = await activityProvider.submitActivities(activities);

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    if (success) {
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.secondaryColor,
          content: ResponsiveText(
            text: 'Your progress has been submitted successfully.',
            type: AppTextType.body,
            customStyle: TextStyle(color: AppColors.surfaceColor),
          ),
        ),
      );
    } else {
      final error = activityProvider.errorMessage;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.secondaryColor,
          content: ResponsiveText(
            text: error ?? 'Unable to submit your progress.',
            type: AppTextType.body,
            customStyle: TextStyle(color: AppColors.surfaceColor),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final compact = width < 700;

    return Dialog(
      backgroundColor: AppColors.surfaceColor,
      insetPadding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 28,
        vertical: 20,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 950),
        child: Padding(
          padding: EdgeInsets.all(compact ? 16 : 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: _isSubmitting
                      ? null
                      : () => Navigator.pop(context),
                  icon: Icon(
                    Icons.close,
                    size: AppDimensions.dashboardIconSize(width),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.backgroundColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.assignment_turned_in_outlined,
                  color: AppColors.primaryColor,
                  size: 38,
                ),
              ),
              ResponsiveGap(
                mobile: AppSpacing.mobileSmallSpace,
                tablet: AppSpacing.tabletSmallSpace,
                web: AppSpacing.webSmallSpace,
              ),
              ResponsiveText(
                text: "Send Today's Progress",
                type: AppTextType.mainHeading,
                textAlign: TextAlign.center,
              ),
              ResponsiveGap(
                mobile: AppSpacing.mobileVerySmallSpace,
                tablet: AppSpacing.tabletVerySmallSpace,
                web: AppSpacing.webVerySmallSpace,
              ),
              ResponsiveText(
                text: 'Provide difficulty level and pain score for each completed exercise.',
                type: AppTextType.body,
                textAlign: TextAlign.center,
              ),
              ResponsiveGap(
                mobile: AppSpacing.mobileLargeSpace,
                tablet: AppSpacing.tabletLargeSpace,
                web: AppSpacing.webLargeSpace,
              ),
              if (_todaysExercises.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: ResponsiveText(
                    text: 'No exercises scheduled for today.',
                    type: AppTextType.body,
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _todaysExercises.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = _todaysExercises[index];

                      return _buildExerciseRow(item.key, item.value, compact);
                    },
                  ),
                ),
              ResponsiveGap(
                mobile: AppSpacing.mobileLargeSpace,
                tablet: AppSpacing.tabletLargeSpace,
                web: AppSpacing.webLargeSpace,
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryColor,
                        side: BorderSide(color: AppColors.primaryColor),
                        minimumSize: const Size(0, 48),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isSubmitting ? null : _submitProgress,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        foregroundColor: AppColors.surfaceColor,
                        minimumSize: const Size(0, 48),
                      ),
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              Icons.send_outlined,
                              size: AppDimensions.buttonIconSize(width),
                            ),
                      label: ResponsiveText(
                        text: _isSubmitting
                            ? 'Submitting...'
                            : 'Submit Progress',
                        type: AppTextType.label,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
