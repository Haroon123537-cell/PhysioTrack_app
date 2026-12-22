import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/theme/app%20button_theme.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Entities/exercises.dart';

import 'section_card.dart';

class ExerciseLibraryCard extends StatefulWidget {
  final List<Exercise> exercises;
  final ValueChanged<Exercise> onAddExercise;
  final ValueChanged<String> onWatchVideo;

  final bool isLoading;
  final String? errorMessage;

  const ExerciseLibraryCard({
    super.key,
    required this.exercises,
    required this.onAddExercise,
    required this.onWatchVideo,
    this.isLoading = false,
    this.errorMessage,
  });

  @override
  State<ExerciseLibraryCard> createState() => _ExerciseLibraryCardState();
}

class _ExerciseLibraryCardState extends State<ExerciseLibraryCard> {
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'All',
    'Knee',
    'Back',
    'Shoulder',
    'Neck',
    'General',
    'Hip',
  ];

  String _selectedCategory = 'All';
  String _searchQuery = '';

  List<Exercise> get _filteredExercises {
    return widget.exercises.where((exercise) {
      final matchesCategory =
          _selectedCategory == 'All' ||
          exercise.category.toLowerCase() == _selectedCategory.toLowerCase();

      final matchesSearch =
          exercise.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          exercise.instructions.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          );

      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final horizontalGap = width < 600
        ? AppSpacing.mobileSmallSpace
        : width < 1024
        ? AppSpacing.tabletSmallSpace
        : AppSpacing.webSmallSpace;

    return SectionCard(
      title: 'Exercise Library',
      icon: Icons.fitness_center_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search exercises
          TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _searchQuery = value.trim();
              });
            },
            decoration: InputDecoration(
              hintText: 'Search exercises (e.g., Quadriceps Set, Leg Raise)...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.textColor,
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();

                        setState(() {
                          _searchQuery = '';
                        });
                      },
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide(color: AppColors.borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(
                  color: AppColors.primaryColor,
                  width: 1.5,
                ),
              ),
            ),
          ),

          SizedBox(height: horizontalGap),

          // Category filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((category) {
                final isSelected = _selectedCategory == category;

                return Padding(
                  padding: EdgeInsets.only(
                    right: width < 600
                        ? AppSpacing.mobileMediumSpace
                        : width < 1024
                        ? AppSpacing.tabletMediumSpace
                        : AppSpacing.webMediumSpace,
                  ),
                  child: ElevatedButton(
                    style: isSelected
                        ? ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryColor,
                            foregroundColor: AppColors.buttonTextColor,
                            textStyle: CommonTextStyles.button,
                            minimumSize: const Size(0, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            shape: const StadiumBorder(),
                            elevation: 0,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          )
                        : AppButtonTheme.secondary(
                            height: 36,
                            horizontalPadding: 18,
                          ),
                    onPressed: () {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                    child: Text(category),
                  ),
                );
              }).toList(),
            ),
          ),

          SizedBox(height: horizontalGap),

          // Exercise list
          if (widget.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            )
          else if (widget.errorMessage != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  widget.errorMessage!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else if (_filteredExercises.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'No exercises found.',
                  style: TextStyle(color: AppColors.textColor),
                ),
              ),
            )
          else
            ..._filteredExercises.map(
              (exercise) => _buildExerciseTile(exercise, width),
            ),
        ],
      ),
    );
  }

  Widget _buildExerciseTile(Exercise exercise, double width) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Exercise name and instructions

          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: 0.8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ResponsiveText(
                      text: exercise.name,
                      type: AppTextType.cardTitle,
                      //customStyle: const TextStyle(color: AppColors.textColor),
                      textAlign: TextAlign.justify,
                    ),

                    const SizedBox(height: 2),

                    ResponsiveText(
                      text: exercise.instructions,
                      type: AppTextType.smallBody,
                      //customStyle: const TextStyle(color: AppColors.textColor),
                      textAlign: TextAlign.justify,
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(width: 6),

          // Watch video button
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Watch button
              ElevatedButton.icon(
                onPressed: exercise.videoUrl.trim().isEmpty
                    ? null
                    : () {
                        widget.onWatchVideo(exercise.videoUrl);
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.backgroundColor,
                  foregroundColor: AppColors.primaryColor,
                  textStyle: CommonTextStyles.button,
                  minimumSize: const Size(0, 30),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  shape: const StadiumBorder(),
                  elevation: 0,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.play_circle_outline_rounded, size: 16),
                label: const Text('Watch'),
              ),

              const SizedBox(width: 8),

              // Add button
              OutlinedButton.icon(
                onPressed: () {
                  widget.onAddExercise(exercise);
                },
                style: AppButtonTheme.secondary(
                  height: 32,
                  horizontalPadding: 10,
                ),
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text('Add'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
