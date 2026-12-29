import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app%20button_theme.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Entities/connection_request.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/connection_request_provider.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Entities/exercises.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Entities/rehab_plan.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Providers/exercise_provider.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Providers/rehab_plan_provider.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Screen/Widgets/exercise_library_card.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Screen/Widgets/patient_selection_dropdown.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Screen/Widgets/section_card.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Screen/Widgets/selected_exercises_card.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class AssignNewPlanScreen extends StatefulWidget {
  const AssignNewPlanScreen({super.key});

  @override
  State<AssignNewPlanScreen> createState() => _AssignNewPlanScreenState();
}

class _AssignNewPlanScreenState extends State<AssignNewPlanScreen> {
  final ScrollController _scrollController = ScrollController();
  String? selectedPatientId;
  final TextEditingController _planname = TextEditingController();
  List<PatientDropdownData> patients = [];
  List<SelectedExerciseItem> selectedExercises = [];

  String _selectedDuration = '1 Week';

  final List<String> _durationOptions = [
    '1 Week',
    '2 Weeks',
    '3 Weeks',
    '4 Weeks',
    '6 Weeks',
    '8 Weeks',
    '12 Weeks',
  ];

  bool isPatientsLoading = true;

  String? patientsError;
  ConnectionRequestProvider? _connectionProvider;
  int _loadRequestId = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final physiotherapistId = FirebaseAuth.instance.currentUser?.uid;

      if (physiotherapistId == null) {
        setState(() {
          isPatientsLoading = false;
          patientsError = 'Please log in again.';
        });
        return;
      }

      _connectionProvider = context.read<ConnectionRequestProvider>();

      _connectionProvider!.addListener(_handlePatientUpdates);

      _connectionProvider!.listenToAcceptedPatients(physiotherapistId);
      context.read<ExerciseProvider>().fetchExercises();
    });
  }

  void _addExercise(Exercise exercise) {
    final alreadyAdded = selectedExercises.any(
      (item) => item.exercise.id == exercise.id,
    );

    if (alreadyAdded) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.secondaryColor,
          content: ResponsiveText(
            text: 'Exercise already added.',
            type: AppTextType.body,
            customStyle: TextStyle(color: AppColors.surfaceColor),
          ),
        ),
      );
      return;
    }

    setState(() {
      selectedExercises.add(SelectedExerciseItem(exercise: exercise));
    });
  }

  Future<void> _assignPlan() async {
    // Validate patient selection.
    if (selectedPatientId == null) {
      _showMessage('Please select a patient.');
      return;
    }

    // Validate plan name.
    final planName = _planname.text.trim();

    if (planName.isEmpty) {
      _showMessage('Please enter a plan name.');
      return;
    }

    // Validate selected exercises.
    if (selectedExercises.isEmpty) {
      _showMessage('Please add at least one exercise.');
      return;
    }

    final unscheduledExercises = selectedExercises
        .where((item) => item.scheduledDays.isEmpty)
        .toList();

    if (unscheduledExercises.isNotEmpty) {
      _showMessage('Please select schedule days for all exercises.');
      return;
    }

    // Get authenticated physiotherapist ID.
    final physiotherapistId = FirebaseAuth.instance.currentUser?.uid;

    if (physiotherapistId == null) {
      _showMessage('Please log in again.');
      return;
    }

    // Convert selected exercises into domain entities.
    final planExercises = selectedExercises.map((item) {
      return PlanExercise(
        exerciseId: item.exercise.id,
        name: item.exercise.name,
        instructions: item.exercise.instructions,
        videoUrl: item.exercise.videoUrl,
        sets: item.sets,
        reps: item.reps,
        holdDuration: item.holdDuration,
        frequencyPerWeek: item.frequencyPerWeek,
        scheduledDays: item.scheduledDays,
      );
    }).toList();

    // Create rehabilitation plan.
    final plan = RehabPlan(
      id: '',
      patientId: selectedPatientId!,
      physiotherapistId: physiotherapistId,
      planName: planName,
      duration: _selectedDuration,
      status: 'active',
      assignedAt: null,
      updatedAt: null,
      exercises: planExercises,
    );

    final provider = context.read<RehabPlanProvider>();

    final planId = await provider.assignPlan(plan);

    if (!mounted) return;

    if (planId != null) {
      _showMessage('Rehabilitation plan assigned successfully.');

      setState(() {
        _planname.clear();
        selectedPatientId = null;
        selectedExercises.clear();
        _selectedDuration = '1 Week';
      });
    } else {
      _showMessage(
        provider.operationErrorMessage ??
            'Unable to assign rehabilitation plan.',
      );
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: ResponsiveText(
          text: message,
          type: AppTextType.body,
          customStyle: TextStyle(color: AppColors.surfaceColor),
        ),
        backgroundColor: AppColors.secondaryColor,
      ),
    );
  }

  Future<void> _openExerciseVideo(String videoUrl) async {
    final uri = Uri.tryParse(videoUrl);

    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      return;
    }

    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Unable to open exercise video: $e');
    }
  }

  void _handlePatientUpdates() {
    final provider = _connectionProvider!;

    if (provider.acceptedPatientsLoading) return;

    if (provider.acceptedPatientsErrorMessage != null) {
      setState(() {
        isPatientsLoading = false;
        patientsError = provider.acceptedPatientsErrorMessage;
      });
      return;
    }

    _loadPatientDetails(provider.acceptedPatients);
  }

  @override
  void dispose() {
    _connectionProvider?.removeListener(_handlePatientUpdates);
    _scrollController.dispose();
    _planname.dispose();
    super.dispose();
  }

  int _calculateAge(DateTime dateOfBirth) {
    final today = DateTime.now();

    int age = today.year - dateOfBirth.year;

    if (today.month < dateOfBirth.month ||
        (today.month == dateOfBirth.month && today.day < dateOfBirth.day)) {
      age--;
    }

    return age;
  }

  Future<void> _loadPatientDetails(List<ConnectionRequest> requests) async {
    final requestId = ++_loadRequestId;

    setState(() {
      isPatientsLoading = true;
      patientsError = null;
    });

    try {
      final provider = _connectionProvider!;

      final results = await Future.wait(
        requests.map((request) async {
          final details = await provider.fetchPatientDetails(request.patientId);

          if (details == null) return null;

          final dobValue = details['dateofbirth'];

          DateTime? dateOfBirth;

          if (dobValue is Timestamp) {
            dateOfBirth = dobValue.toDate();
          } else if (dobValue is DateTime) {
            dateOfBirth = dobValue;
          }

          if (dateOfBirth == null) return null;

          return PatientDropdownData(
            id: request.patientId,
            name: details['fullName'] as String? ?? 'Unknown Patient',
            gender: details['gender'] as String? ?? 'Not specified',
            age: _calculateAge(dateOfBirth),
            condition: request.condition,
          );
        }),
      );

      if (!mounted || requestId != _loadRequestId) return;

      setState(() {
        patients = results.whereType<PatientDropdownData>().toList();

        if (selectedPatientId != null &&
            !patients.any((p) => p.id == selectedPatientId)) {
          selectedPatientId = null;
        }

        isPatientsLoading = false;
      });
    } catch (e) {
      if (!mounted || requestId != _loadRequestId) return;

      setState(() {
        isPatientsLoading = false;
        patientsError = 'Unable to load patients: $e';
      });
    }
  }

  Widget _buildPatientSelection() {
    if (isPatientsLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (patientsError != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(patientsError!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              final provider = _connectionProvider;
              if (provider == null) return;

              final userId = FirebaseAuth.instance.currentUser?.uid;
              if (userId == null) return;

              provider.listenToAcceptedPatients(userId);
            },
            child: const Text('Try Again'),
          ),
        ],
      );
    }

    if (patients.isEmpty) {
      return const Text(
        'No connected patients available. Accept a patient connection request first.',
      );
    }

    return PatientSelectionDropdown(
      patients: patients,
      selectedPatientId: selectedPatientId,
      onChanged: (patientId) {
        setState(() {
          selectedPatientId = patientId;
        });
      },
    );
  }

  void _updateExercise(SelectedExerciseItem updatedItem) {
    setState(() {
      final index = selectedExercises.indexWhere(
        (item) => item.exercise.id == updatedItem.exercise.id,
      );

      if (index != -1) {
        selectedExercises[index] = updatedItem;
      }
    });
  }

  void _removeExercise(SelectedExerciseItem item) {
    setState(() {
      selectedExercises.removeWhere(
        (exercise) => exercise.exercise.id == item.exercise.id,
      );
    });
  }

  void _clearAllExercises() {
    setState(() {
      selectedExercises.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final buttonPadding = width < 600
        ? AppSpacing.mobileLargeSpace
        : width < 1024
        ? AppSpacing.tabletLargeSpace
        : AppSpacing.webLargeSpace;
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: ResponsiveText(
          text: "Assign New Plan",
          type: AppTextType.sectionHeading,
          customStyle: TextStyle(color: AppColors.textColor),
        ),
      ),

      body: SafeArea(
        child: Scrollbar(
          thumbVisibility: true,
          controller: _scrollController,
          child: SingleChildScrollView(
            controller: _scrollController,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),
                  SectionCard(
                    title: "Select Patient",
                    icon: Icons.person_outline_rounded,
                    child: _buildPatientSelection(),
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),

                  SectionCard(
                    title: "Plan Information",
                    icon: Icons.assignment_outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ResponsiveGap(
                          mobile: AppSpacing.mobileSmallSpace,
                          tablet: AppSpacing.tabletSmallSpace,
                          web: AppSpacing.webSmallSpace,
                        ),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Plan Name
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ResponsiveText(
                                        text: 'Plan Name',
                                        type: AppTextType.label,
                                      ),
                                      const Text(
                                        '*',
                                        style: TextStyle(
                                          color: Colors.red,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),

                                  ResponsiveGap(
                                    mobile: AppSpacing.mobileVerySmallSpace,
                                    tablet: AppSpacing.tabletVerySmallSpace,
                                    web: AppSpacing.webVerySmallSpace,
                                  ),

                                  TextField(
                                    controller: _planname,
                                    decoration: InputDecoration(
                                      hintText: 'Enter plan name',
                                      hintStyle: TextStyle(
                                        color: AppColors.textColor,
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 12,
                                          ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: AppColors.borderColor,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(
                                          color: AppColors.primaryColor,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(width: AppSpacing.mobileMediumSpace),

                            // Duration
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ResponsiveText(
                                    text: 'Duration (Optional)',
                                    type: AppTextType.label,
                                  ),

                                  ResponsiveGap(
                                    mobile: AppSpacing.mobileVerySmallSpace,
                                    tablet: AppSpacing.tabletVerySmallSpace,
                                    web: AppSpacing.webVerySmallSpace,
                                  ),

                                  DropdownButtonFormField<String>(
                                    initialValue: _selectedDuration,
                                    isExpanded: true,
                                    decoration: InputDecoration(
                                      prefixIcon: const Icon(
                                        Icons.calendar_today_outlined,
                                        color: AppColors.primaryColor,
                                        size: 18,
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 12,
                                          ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: AppColors.borderColor,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(
                                          color: AppColors.primaryColor,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                    items: _durationOptions.map((duration) {
                                      return DropdownMenuItem<String>(
                                        value: duration,
                                        child: Text(
                                          duration,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      if (value == null) return;

                                      setState(() {
                                        _selectedDuration = value;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),
                  Consumer<ExerciseProvider>(
                    builder: (context, provider, child) {
                      return ExerciseLibraryCard(
                        exercises: provider.exercises,
                        isLoading: provider.isLoading,
                        errorMessage: provider.errorMessage,

                        onAddExercise: _addExercise,

                        onWatchVideo: _openExerciseVideo,
                      );
                    },
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),
                  SelectedExercisesCard(
                    selectedExercises: selectedExercises,

                    onUpdate: _updateExercise,

                    onRemove: _removeExercise,

                    onClearAll: _clearAllExercises,

                    onWatchVideo: _openExerciseVideo,
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileMediumSpace,
                    tablet: AppSpacing.tabletMediumSpace,
                    web: AppSpacing.webMediumSpace,
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: AppButtonTheme.primary(
                        horizontalPadding: buttonPadding,
                      ),
                      onPressed: context.watch<RehabPlanProvider>().isProcessing
                          ? null
                          : _assignPlan,
                      child: Consumer<RehabPlanProvider>(
                        builder: (context, provider, child) {
                          return Center(
                            child: provider.isProcessing
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.surfaceColor,
                                    ),
                                  )
                                : ResponsiveText(
                                    text: 'Assign New Plan',
                                    type: AppTextType.button,
                                    customStyle: TextStyle(
                                      color: AppColors.surfaceColor,
                                    ),
                                  ),
                          );
                        },
                      ),
                    ),
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileLargeSpace,
                    tablet: AppSpacing.tabletLargeSpace,
                    web: AppSpacing.webLargeSpace,
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileLargeSpace,
                    tablet: AppSpacing.tabletLargeSpace,
                    web: AppSpacing.webLargeSpace,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
