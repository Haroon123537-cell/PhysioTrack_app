import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/features/Routine Assignment Engine/Domain Layer/Entities/rehab_plan.dart';

class EditPlanExercisesCard extends StatefulWidget {
  final List<PlanExercise> exercises;
  final ValueChanged<List<PlanExercise>> onExercisesChanged;

  const EditPlanExercisesCard({
    super.key,
    required this.exercises,
    required this.onExercisesChanged,
  });

  @override
  State<EditPlanExercisesCard> createState() => _EditPlanExercisesCardState();
}

class _EditPlanExercisesCardState extends State<EditPlanExercisesCard> {
  late List<PlanExercise> _exercises;

  final List<int> _setOptions = [1, 2, 3, 4, 5, 6];
  final List<int> _repOptions = [5, 8, 10, 12, 15, 20, 25, 30];
  final List<int> _holdOptions = [5, 10, 15, 20, 30, 45, 60];
  final List<int> _frequencyOptions = [1, 2, 3, 4, 5, 6, 7];

  @override
  void initState() {
    super.initState();
    _exercises = List.from(widget.exercises);
  }

  @override
  void didUpdateWidget(covariant EditPlanExercisesCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.exercises != widget.exercises) {
      _exercises = List.from(widget.exercises);
    }
  }

  void _notifyChanges() {
    widget.onExercisesChanged(List.unmodifiable(_exercises));
  }

  PlanExercise _copyExercise(
    PlanExercise exercise, {
    int? sets,
    int? reps,
    int? holdDuration,
    int? frequencyPerWeek,
    List<String>? scheduledDays,
  }) {
    return PlanExercise(
      exerciseId: exercise.exerciseId,
      name: exercise.name,
      instructions: exercise.instructions,
      videoUrl: exercise.videoUrl,
      sets: sets ?? exercise.sets,
      reps: reps ?? exercise.reps,
      holdDuration: holdDuration ?? exercise.holdDuration,
      frequencyPerWeek: frequencyPerWeek ?? exercise.frequencyPerWeek,
      scheduledDays: scheduledDays ?? exercise.scheduledDays,
    );
  }

  void _updateExercise(int index, PlanExercise updatedExercise) {
    setState(() {
      _exercises[index] = updatedExercise;
    });

    _notifyChanges();
  }

  void _removeExercise(int index) {
    setState(() {
      _exercises.removeAt(index);
    });

    _notifyChanges();
  }

  void _reorderExercises(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }

      final exercise = _exercises.removeAt(oldIndex);
      _exercises.insert(newIndex, exercise);
    });

    _notifyChanges();
  }

  Future<void> _watchVideo(String videoUrl) async {
    if (videoUrl.trim().isEmpty) {
      _showMessage('No demonstration video available.');
      return;
    }

    final uri = Uri.tryParse(videoUrl.trim());

    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      _showMessage('Invalid video link.');
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        _showMessage('Could not open the video link.');
      }
    } catch (e) {
      _showMessage('Could not open the video link.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showAddExerciseDialog() async {
    final nameController = TextEditingController();
    final instructionsController = TextEditingController();
    final videoController = TextEditingController();

    int sets = 3;
    int reps = 10;
    int holdDuration = 15;

    List<String> scheduledDays = [];
    final newExercise = await showDialog<PlanExercise>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: ResponsiveText(
                text: 'Add Exercise',
                type: AppTextType.label,
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Exercise Name',
                        hintText: 'Enter exercise name',
                      ),
                    ),
                    ResponsiveGap(
                      mobile: AppSpacing.mobileSmallSpace,
                      tablet: AppSpacing.tabletSmallSpace,
                      web: AppSpacing.webSmallSpace,
                    ),
                    TextField(
                      controller: instructionsController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Instructions',
                        hintText: 'Enter exercise instructions',
                      ),
                    ),
                    ResponsiveGap(
                      mobile: AppSpacing.mobileSmallSpace,
                      tablet: AppSpacing.tabletSmallSpace,
                      web: AppSpacing.webSmallSpace,
                    ),
                    TextField(
                      controller: videoController,
                      decoration: const InputDecoration(
                        labelText: 'Video URL',
                        hintText: 'https://...',
                      ),
                    ),
                    ResponsiveGap(
                      mobile: AppSpacing.mobileMediumSpace,
                      tablet: AppSpacing.tabletMediumSpace,
                      web: AppSpacing.webMediumSpace,
                    ),

                    _dialogDropdown(
                      label: 'Sets',
                      value: sets,
                      options: _setOptions,
                      onChanged: (value) {
                        setDialogState(() => sets = value);
                      },
                    ),
                    _dialogDropdown(
                      label: 'Reps',
                      value: reps,
                      options: _repOptions,
                      onChanged: (value) {
                        setDialogState(() => reps = value);
                      },
                    ),
                    _dialogDropdown(
                      label: 'Hold Duration (seconds)',
                      value: holdDuration,
                      options: _holdOptions,
                      onChanged: (value) {
                        setDialogState(() => holdDuration = value);
                      },
                    ),
                    const SizedBox(height: 12),

                    const Align(
                      alignment: Alignment.centerLeft,
                      child: ResponsiveText(
                        text: 'Schedule Days',
                        type: AppTextType.label,
                        customStyle: TextStyle(color: AppColors.textColor),
                      ),
                    ),

                    ResponsiveGap(
                      mobile: AppSpacing.mobileVerySmallSpace,
                      tablet: AppSpacing.tabletVerySmallSpace,
                      web: AppSpacing.webVerySmallSpace,
                    ),

                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children:
                          [
                            'Monday',
                            'Tuesday',
                            'Wednesday',
                            'Thursday',
                            'Friday',
                            'Saturday',
                            'Sunday',
                          ].map((day) {
                            return FilterChip(
                              label: Text(day),
                              selected: scheduledDays.contains(day),
                              onSelected: (selected) {
                                setDialogState(() {
                                  if (selected) {
                                    scheduledDays.add(day);
                                  } else {
                                    scheduledDays.remove(day);
                                  }
                                });
                              },
                            );
                          }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: ResponsiveText(text: 'Cancel', type: AppTextType.body),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (nameController.text.trim().isEmpty ||
                        instructionsController.text.trim().isEmpty) {
                      return;
                    }
                    if (scheduledDays.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: AppColors.secondaryColor,
                          content: ResponsiveText(
                            text: 'Please select at least one schedule day.',
                            type: AppTextType.body,
                            customStyle: TextStyle(
                              color: AppColors.surfaceColor,
                            ),
                          ),
                        ),
                      );
                      return;
                    }

                    final exercise = PlanExercise(
                      exerciseId: DateTime.now().microsecondsSinceEpoch
                          .toString(),
                      name: nameController.text.trim(),
                      instructions: instructionsController.text.trim(),
                      videoUrl: videoController.text.trim(),
                      sets: sets,
                      reps: reps,
                      holdDuration: holdDuration,
                      frequencyPerWeek: scheduledDays.length,
                      scheduledDays: List<String>.from(scheduledDays),
                    );

                    Navigator.pop(dialogContext, exercise);
                  },
                  child: ResponsiveText(
                    text: 'Add Exercise',
                    type: AppTextType.label,
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    instructionsController.dispose();
    videoController.dispose();

    if (newExercise != null) {
      setState(() {
        _exercises.add(newExercise);
      });

      _notifyChanges();
    }
  }

  Widget _dialogDropdown({
    required String label,
    required int value,
    required List<int> options,
    required ValueChanged<int> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<int>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        items: options.map((option) {
          return DropdownMenuItem(
            value: option,
            child: ResponsiveText(text: '$option', type: AppTextType.body),
          );
        }).toList(),
        onChanged: (value) {
          if (value != null) onChanged(value);
        },
      ),
    );
  }

  Widget _buildExerciseDropdown({
    required String label,
    required int value,
    required List<int> options,
    required ValueChanged<int?> onChanged,
    required IconData icon,
  }) {
    // Include the existing value if it isn't in the standard options.
    final availableOptions = {...options, value}.toList()..sort();

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: AppColors.primaryColor),
              const SizedBox(width: 5),
              Flexible(
                child: ResponsiveText(
                  text: label,
                  type: AppTextType.label,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          ResponsiveGap(
            mobile: AppSpacing.mobileVerySmallSpace,
            tablet: AppSpacing.tabletVerySmallSpace,
            web: AppSpacing.webVerySmallSpace,
          ),
          DropdownButtonFormField<int>(
            initialValue: value,
            isExpanded: true,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 8,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFD5E2DF)),
              ),
            ),
            items: availableOptions.map((option) {
              return DropdownMenuItem(
                value: option,
                child: ResponsiveText(text: '$option', type: AppTextType.body),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseItem(int index) {
    final exercise = _exercises[index];

    return Container(
      key: ValueKey(exercise.exerciseId),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD5E2DF)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ReorderableDragStartListener(
                index: index,
                child: Padding(
                  padding: const EdgeInsets.only(top: 5, right: 12),
                  child: Icon(
                    Icons.drag_indicator,
                    color: Colors.blueGrey.shade400,
                  ),
                ),
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ResponsiveText(
                      text: exercise.name,
                      type: AppTextType.sectionHeading,
                    ),
                    ResponsiveGap(
                      mobile: AppSpacing.mobileVerySmallSpace,
                      tablet: AppSpacing.tabletVerySmallSpace,
                      web: AppSpacing.webVerySmallSpace,
                    ),
                    ResponsiveText(
                      text: exercise.instructions,
                      type: AppTextType.smallBody,
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 6),

              TextButton.icon(
                onPressed: () => _watchVideo(exercise.videoUrl),
                icon: const Icon(Icons.play_arrow, size: 17),
                label: ResponsiveText(text: 'Watch', type: AppTextType.label),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF16834A),
                  backgroundColor: const Color(0xFFE8F7F0),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),

              IconButton(
                onPressed: () => _removeExercise(index),
                icon: const Icon(Icons.close, size: 20),
                color: Colors.redAccent,
                tooltip: 'Remove exercise',
              ),
            ],
          ),

          ResponsiveGap(
            mobile: AppSpacing.mobileSmallSpace,
            tablet: AppSpacing.tabletSmallSpace,
            web: AppSpacing.webSmallSpace,
          ),

          Row(
            children: [
              _buildExerciseDropdown(
                label: 'Sets',
                value: exercise.sets,
                options: _setOptions,
                icon: Icons.layers,
                onChanged: (value) {
                  if (value != null) {
                    _updateExercise(
                      index,
                      _copyExercise(exercise, sets: value),
                    );
                  }
                },
              ),
              const SizedBox(width: 8),
              _buildExerciseDropdown(
                label: 'Reps',
                value: exercise.reps,
                options: _repOptions,
                icon: Icons.autorenew,
                onChanged: (value) {
                  if (value != null) {
                    _updateExercise(
                      index,
                      _copyExercise(exercise, reps: value),
                    );
                  }
                },
              ),
              const SizedBox(width: 8),
              _buildExerciseDropdown(
                label: 'Hold (sec)',
                value: exercise.holdDuration,
                options: _holdOptions,
                icon: Icons.timer_outlined,
                onChanged: (value) {
                  if (value != null) {
                    _updateExercise(
                      index,
                      _copyExercise(exercise, holdDuration: value),
                    );
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 12),

          Align(
            alignment: Alignment.centerLeft,
            child: ResponsiveText(
              text: 'Schedule Days',
              type: AppTextType.label,
            ),
          ),

          ResponsiveGap(
            mobile: AppSpacing.mobileVerySmallSpace,
            tablet: AppSpacing.tabletVerySmallSpace,
            web: AppSpacing.webVerySmallSpace,
          ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children:
                [
                  'Monday',
                  'Tuesday',
                  'Wednesday',
                  'Thursday',
                  'Friday',
                  'Saturday',
                  'Sunday',
                ].map((day) {
                  return FilterChip(
                    label: Text(day),
                    selected: exercise.scheduledDays.contains(day),
                    onSelected: (selected) {
                      final updatedDays = List<String>.from(
                        exercise.scheduledDays,
                      );

                      if (selected) {
                        updatedDays.add(day);
                      } else {
                        updatedDays.remove(day);
                      }

                      _updateExercise(
                        index,
                        _copyExercise(
                          exercise,
                          scheduledDays: updatedDays,
                          frequencyPerWeek: updatedDays.length,
                        ),
                      );
                    },
                  );
                }).toList(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD5E2DF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.fitness_center,
                color: AppColors.primaryColor,
                size: 23,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ResponsiveText(
                  text: 'Exercises (${_exercises.length})',
                  type: AppTextType.cardTitle,
                ),
              ),
              OutlinedButton.icon(
                onPressed: _showAddExerciseDialog,
                icon: const Icon(Icons.add, size: 19),
                label: ResponsiveText(
                  text: 'Add Exercise',
                  type: AppTextType.label,
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryColor,
                  side: BorderSide(color: AppColors.primaryColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
              ),
            ],
          ),

          ResponsiveGap(
            mobile: AppSpacing.mobileSmallSpace,
            tablet: AppSpacing.tabletSmallSpace,
            web: AppSpacing.webMediumSpace,
          ),
          if (_exercises.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: ResponsiveText(
                  text: 'No exercises added yet.',
                  type: AppTextType.body,
                ),
              ),
            )
          else
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: _exercises.length,
              onReorder: _reorderExercises,
              itemBuilder: (context, index) {
                return _buildExerciseItem(index);
              },
            ),
        ],
      ),
    );
  }
}
