import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Entities/exercises.dart';

import 'section_card.dart';

class SelectedExerciseItem {
  final Exercise exercise;
  final int sets;
  final int reps;
  final int holdDuration;
  final int frequencyPerWeek;
  final List<String> scheduledDays;

  SelectedExerciseItem({
    required this.exercise,
    this.sets = 3,
    this.reps = 10,
    this.holdDuration = 15,
    this.frequencyPerWeek = 3,
    this.scheduledDays = const [],
  });

  SelectedExerciseItem copyWith({
    int? sets,
    int? reps,
    int? holdDuration,
    int? frequencyPerWeek,
    List<String>? scheduledDays,
  }) {
    return SelectedExerciseItem(
      exercise: exercise,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      holdDuration: holdDuration ?? this.holdDuration,
      frequencyPerWeek: frequencyPerWeek ?? this.frequencyPerWeek,
      scheduledDays: scheduledDays ?? this.scheduledDays,
    );
  }
}

class SelectedExercisesCard extends StatelessWidget {
  final List<SelectedExerciseItem> selectedExercises;
  final ValueChanged<SelectedExerciseItem> onUpdate;
  final ValueChanged<SelectedExerciseItem> onRemove;
  final VoidCallback onClearAll;
  final ValueChanged<String> onWatchVideo;

  const SelectedExercisesCard({
    super.key,
    required this.selectedExercises,
    required this.onUpdate,
    required this.onRemove,
    required this.onClearAll,
    required this.onWatchVideo,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final verticalGap = width < 600
        ? AppSpacing.mobileSmallSpace
        : width < 1024
        ? AppSpacing.tabletSmallSpace
        : AppSpacing.webSmallSpace;

    return SectionCard(
      title: 'Selected Exercises (${selectedExercises.length})',
      icon: Icons.assignment_outlined,
      trailing: selectedExercises.isEmpty
          ? null
          : TextButton.icon(
              onPressed: onClearAll,
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: const TextStyle(fontWeight: FontWeight.w500),
              ),
              icon: const Icon(Icons.delete_outline_rounded, size: 17),
              label: ResponsiveText(
                text: 'Clear All',
                type: AppTextType.label,
                customStyle: TextStyle(color: Colors.red),
              ),
            ),
      child: selectedExercises.isEmpty
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: ResponsiveText(
                  text: 'No exercises added yet.\nSelect exercises from the Exercise Library.',
                  type: AppTextType.body,
                  textAlign: TextAlign.center,
                  //style: TextStyle(color: AppColors.textColor),
                ),
              ),
            )
          : Column(
              children: List.generate(selectedExercises.length, (index) {
                final item = selectedExercises[index];

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == selectedExercises.length - 1
                        ? 0
                        : verticalGap,
                  ),
                  child: _SelectedExerciseTile(
                    item: item,
                    onUpdate: onUpdate,
                    onRemove: onRemove,
                    onWatchVideo: onWatchVideo,
                  ),
                );
              }),
            ),
    );
  }
}

class _SelectedExerciseTile extends StatelessWidget {
  final SelectedExerciseItem item;
  final ValueChanged<SelectedExerciseItem> onUpdate;
  final ValueChanged<SelectedExerciseItem> onRemove;
  final ValueChanged<String> onWatchVideo;

  const _SelectedExerciseTile({
    required this.item,
    required this.onUpdate,
    required this.onRemove,
    required this.onWatchVideo,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final horizontalPadding = width < 600
        ? AppSpacing.mobileSmallSpace
        : width < 1024
        ? AppSpacing.tabletSmallSpace
        : AppSpacing.webSmallSpace;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(horizontalPadding),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor, width: 0.7),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Exercise heading and actions

          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 600;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag indicator
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.drag_indicator_rounded,
                      color: AppColors.textColor,
                      size: 20,
                    ),
                  ),

                  const SizedBox(width: 6),

                  // Exercise name and instructions
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ResponsiveText(
                          text: item.exercise.name,
                          type: AppTextType.cardTitle,
                          customStyle: const TextStyle(
                            color: AppColors.textColor,
                          ),
                        ),

                        const SizedBox(height: 2),

                        SizedBox(
                          width:
                              constraints.maxWidth * (isMobile ? 0.95 : 0.58),
                          child: ResponsiveText(
                            text: item.exercise.instructions,
                            type: AppTextType.smallBody,
                            customStyle: const TextStyle(
                              color: AppColors.textColor,
                            ),
                            textAlign: TextAlign.justify,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 6),

                  // Watch button
                  Padding(
                    padding: const EdgeInsets.only(top: 0),
                    child: ElevatedButton.icon(
                      onPressed: item.exercise.videoUrl.trim().isEmpty
                          ? null
                          : () {
                              onWatchVideo(item.exercise.videoUrl);
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.backgroundColor,
                        foregroundColor: AppColors.primaryColor,
                        textStyle: CommonTextStyles.button,
                        minimumSize: const Size(0, 30),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        shape: const StadiumBorder(),
                        elevation: 0,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(
                        Icons.play_circle_outline_rounded,
                        size: 16,
                      ),
                      label: const Text('Watch'),
                    ),
                  ),

                  // Remove button
                  SizedBox(
                    width: 32,
                    height: 30,
                    child: IconButton(
                      onPressed: () => onRemove(item),
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textColor,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          SizedBox(height: horizontalPadding),

          // Exercise customization fields
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 600) {
                return Row(
                  children: [
                    Expanded(
                      child: _buildSetting(
                        icon: Icons.layers_outlined,
                        label: 'Sets',
                        value: item.sets,
                        values: const [1, 2, 3, 4, 5],
                        onChanged: (value) {
                          onUpdate(item.copyWith(sets: value));
                        },
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: _buildSetting(
                        icon: Icons.autorenew_rounded,
                        label: 'Reps',
                        value: item.reps,
                        values: const [5, 10, 15, 20, 25, 30],
                        onChanged: (value) {
                          onUpdate(item.copyWith(reps: value));
                        },
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: _buildSetting(
                        icon: Icons.timer_outlined,
                        label: 'Hold',
                        value: item.holdDuration,
                        values: const [5, 10, 15, 20, 30, 45, 60],
                        suffix: 'Sec',
                        onChanged: (value) {
                          onUpdate(item.copyWith(holdDuration: value));
                        },
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: _buildSetting(
                        icon: Icons.calendar_month_outlined,
                        label: 'Frequency',
                        value: item.frequencyPerWeek,
                        values: const [1, 2, 3, 4, 5, 6, 7],
                        suffix: 'Times/Week',
                        onChanged: (value) {
                          onUpdate(item.copyWith(frequencyPerWeek: value));
                        },
                      ),
                    ),
                  ],
                );
              }

              return Wrap(
                spacing: 12,
                runSpacing: horizontalPadding,
                children: [
                  SizedBox(
                    width: (constraints.maxWidth - 12) / 2,
                    child: _buildSetting(
                      icon: Icons.layers_outlined,
                      label: 'Sets',
                      value: item.sets,
                      values: const [1, 2, 3, 4, 5],
                      onChanged: (value) {
                        onUpdate(item.copyWith(sets: value));
                      },
                    ),
                  ),

                  SizedBox(
                    width: (constraints.maxWidth - 12) / 2,
                    child: _buildSetting(
                      icon: Icons.autorenew_rounded,
                      label: 'Reps',
                      value: item.reps,
                      values: const [5, 10, 15, 20, 25, 30],
                      onChanged: (value) {
                        onUpdate(item.copyWith(reps: value));
                      },
                    ),
                  ),

                  SizedBox(
                    width: (constraints.maxWidth - 12) / 2,
                    child: _buildSetting(
                      icon: Icons.timer_outlined,
                      label: 'Hold',
                      value: item.holdDuration,
                      values: const [5, 10, 15, 20, 30, 45, 60],
                      suffix: 'Sec',
                      onChanged: (value) {
                        onUpdate(item.copyWith(holdDuration: value));
                      },
                    ),
                  ),

                  SizedBox(
                    width: (constraints.maxWidth - 12) / 2,
                    child: _buildSetting(
                      icon: Icons.calendar_month_outlined,
                      label: 'Frequency',
                      value: item.frequencyPerWeek,
                      values: const [1, 2, 3, 4, 5, 6, 7],
                      suffix: 'Times/Week',
                      onChanged: (value) {
                        onUpdate(item.copyWith(frequencyPerWeek: value));
                      },
                    ),
                  ),
                ],
              );
            },
          ),
          ResponsiveGap(
            mobile: AppSpacing.mobileMediumSpace,
            tablet: AppSpacing.tabletMediumSpace,
            web: AppSpacing.webMediumSpace,
          ),
          ResponsiveText(
            text: 'Schedule Days',
            type: AppTextType.label,
            customStyle: const TextStyle(color: AppColors.textColor),
          ),

          ResponsiveGap(
            mobile: AppSpacing.mobileSmallSpace,
            tablet: AppSpacing.tabletSmallSpace,
            web: AppSpacing.webSmallSpace,
          ),

          Wrap(
            spacing: 8,
            runSpacing: 8,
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
                  final isSelected = item.scheduledDays.contains(day);

                  return FilterChip(
                    label: Text(day),
                    selected: isSelected,
                    selectedColor: AppColors.primaryColor.withValues(
                      alpha: 0.15,
                    ),
                    checkmarkColor: AppColors.primaryColor,
                    labelStyle: TextStyle(
                      color: isSelected
                          ? AppColors.primaryColor
                          : AppColors.textColor,
                    ),
                    onSelected: (selected) {
                      final updatedDays = List<String>.from(item.scheduledDays);

                      if (selected) {
                        updatedDays.add(day);
                      } else {
                        updatedDays.remove(day);
                      }

                      onUpdate(
                        item.copyWith(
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

  Widget _buildSetting({
    required IconData icon,
    required String label,
    required int value,
    required List<int> values,
    required ValueChanged<int> onChanged,
    String? suffix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppColors.primaryColor),

            const SizedBox(width: 4),

            Expanded(
              child: ResponsiveText(
                text: label,
                type: AppTextType.label,
                customStyle: const TextStyle(color: AppColors.textColor),
              ),
            ),
          ],
        ),

        const SizedBox(height: 4),

        DropdownButtonFormField<int>(
          initialValue: value,
          isExpanded: true,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surfaceColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 7,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: AppColors.primaryColor,
                width: 1.5,
              ),
            ),
          ),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textColor,
            size: 18,
          ),
          style: CommonTextStyles.smallBody.copyWith(
            color: AppColors.textColor,
          ),
          items: values.map((number) {
            return DropdownMenuItem<int>(
              value: number,
              child: Text(
                suffix == null ? '$number' : '$number $suffix',
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (newValue) {
            if (newValue != null) {
              onChanged(newValue);
            }
          },
        ),
      ],
    );
  }
}
