import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app%20button_theme.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/patient_provider.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Entities/rehab_plan.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Providers/rehab_plan_provider.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Screen/Widgets/edit_plan_exercises_card.dart';
import 'package:provider/provider.dart';

class EditPlanScreen extends StatefulWidget {
  final String planId;

  const EditPlanScreen({super.key, required this.planId});

  @override
  State<EditPlanScreen> createState() => _EditPlanScreenState();
}

class _EditPlanScreenState extends State<EditPlanScreen> {
  List<PlanExercise> editedExercises = [];
  RehabPlan? currentPlan;
  bool isScreenLoading = true;
  String? screenError;
  bool isloading = false;

  final TextEditingController _planNameController = TextEditingController();

  String? selectedDuration;

  final List<String> durationOptions = [
    '1 Week',
    '2 Weeks',
    '3 Weeks',
    '4 Weeks',
    '5 Weeks',
    '6 Weeks',
    '8 Weeks',
    '12 Weeks',
  ];

  Future<void> _saveChanges() async {
    // Check whether the plan is available.
    if (currentPlan == null) return;

    // Validate plan name.
    if (_planNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a plan name.')),
      );
      return;
    }

    if (selectedDuration == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.surfaceColor,
          content: ResponsiveText(
            text: 'Please select plan duration.',
            type: AppTextType.body,
            customStyle: TextStyle(color: AppColors.secondaryColor),
          ),
        ),
      );
      return;
    }

    // Create updated plan using the existing plan information.
    final updatedPlan = RehabPlan(
      id: currentPlan!.id,
      patientId: currentPlan!.patientId,
      physiotherapistId: currentPlan!.physiotherapistId,
      planName: _planNameController.text.trim(),
      duration: selectedDuration!,
      status: currentPlan!.status,
      assignedAt: currentPlan!.assignedAt,
      updatedAt: DateTime.now(),
      exercises: editedExercises,
    );

    // Call the existing provider.
    final success = await context.read<RehabPlanProvider>().updatePlan(
      updatedPlan,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.surfaceColor,
          content: ResponsiveText(
            text: 'Rehabilitation plan updated successfully!',
            type: AppTextType.body,
            customStyle: TextStyle(color: AppColors.secondaryColor),
          ),
        ),
      );

      Navigator.pop(context);
    } else {
      final errorMessage = context
          .read<RehabPlanProvider>()
          .operationErrorMessage;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.surfaceColor,
          content: ResponsiveText(
            text: errorMessage ?? 'Failed to update rehabilitation plan.',
            type: AppTextType.body,
            customStyle: TextStyle(color: AppColors.secondaryColor),
          ),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _loadPlanAndPatient();
  }

  Future<void> _loadPlanAndPatient() async {
    try {
      final rehabPlanProvider = context.read<RehabPlanProvider>();

      final plan = await rehabPlanProvider.fetchPlanById(widget.planId);

      if (!mounted) return;

      if (plan == null) {
        setState(() {
          screenError = 'Rehabilitation plan not found.';
          isScreenLoading = false;
        });
        return;
      }

      currentPlan = plan;
      editedExercises = List<PlanExercise>.from(plan.exercises);

      _planNameController.text = plan.planName;

      selectedDuration = durationOptions.contains(plan.duration)
          ? plan.duration
          : plan.duration;

      if (!durationOptions.contains(plan.duration)) {
        durationOptions.add(plan.duration);
      }

      await context.read<PatientProvider>().fetchPatient(plan.patientId);

      if (!mounted) return;

      setState(() {
        isScreenLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        screenError = 'Failed to load plan details.';
        isScreenLoading = false;
      });
    }
  }

  Widget _buildPatientInformationCard({
    required Map<String, dynamic> patientData,
  }) {
    final String patientName = patientData['fullName']?.toString() ?? 'Patient';

    final String gender = patientData['gender']?.toString() ?? 'Not specified';

    final String? profilePicture = patientData['profilePicture']?.toString();

    // Read patient's date of birth
    DateTime? dateOfBirth;

    final dobValue = patientData['dateofbirth'];

    if (dobValue is Timestamp) {
      dateOfBirth = dobValue.toDate();
    } else if (dobValue is DateTime) {
      dateOfBirth = dobValue;
    }

    // Calculate patient's age
    String ageText = 'Age unavailable';

    if (dateOfBirth != null) {
      final today = DateTime.now();

      int age = today.year - dateOfBirth.year;

      if (today.month < dateOfBirth.month ||
          (today.month == dateOfBirth.month && today.day < dateOfBirth.day)) {
        age--;
      }

      ageText = '$age years';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD5E2DF), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Patient profile picture
          CircleAvatar(
            radius: 42,
            backgroundColor: AppColors.backgroundColor,
            backgroundImage: profilePicture != null && profilePicture.isNotEmpty
                ? NetworkImage(profilePicture)
                : null,
            child: profilePicture == null || profilePicture.isEmpty
                ? Icon(
                    Icons.person_outline,
                    size: 42,
                    color: AppColors.primaryColor,
                  )
                : null,
          ),

          const SizedBox(width: 16),

          // Patient information
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ResponsiveText(text: patientName, type: AppTextType.cardTitle),

                ResponsiveGap(
                  mobile: AppSpacing.mobileVerySmallSpace,
                  tablet: AppSpacing.tabletVerySmallSpace,
                  web: AppSpacing.webVerySmallSpace,
                ),

                ResponsiveText(
                  text: '$gender  •  $ageText',
                  type: AppTextType.body,
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Assigned status
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F7F0),
              borderRadius: BorderRadius.circular(20),
            ),
            child: ResponsiveText(
              text: 'Assigned',
              type: AppTextType.body,
              customStyle: const TextStyle(
                color: Color(0xFF16834A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanDetailsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
                Icons.assignment_outlined,
                color: AppColors.primaryColor,
                size: 23,
              ),
              const SizedBox(width: 10),
              ResponsiveText(text: 'Plan Details', type: AppTextType.cardTitle),
            ],
          ),

          ResponsiveGap(
            mobile: AppSpacing.mobileMediumSpace,
            tablet: AppSpacing.tabletMediumSpace,
            web: AppSpacing.webMediumSpace,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ResponsiveText(text: 'Plan Name *', type: AppTextType.body),
                    ResponsiveGap(
                      mobile: AppSpacing.mobileVerySmallSpace,
                      tablet: AppSpacing.tabletVerySmallSpace,
                      web: AppSpacing.webVerySmallSpace,
                    ),
                    TextFormField(
                      controller: _planNameController,
                      decoration: InputDecoration(
                        hintText: 'Enter plan name',
                        filled: true,
                        fillColor: AppColors.surfaceColor,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFD5E2DF),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFD5E2DF),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ResponsiveText(text: 'Duration', type: AppTextType.body),
                    ResponsiveGap(
                      mobile: AppSpacing.mobileVerySmallSpace,
                      tablet: AppSpacing.tabletVerySmallSpace,
                      web: AppSpacing.webVerySmallSpace,
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: selectedDuration,
                      isExpanded: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.surfaceColor,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFD5E2DF),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFD5E2DF),
                          ),
                        ),
                      ),
                      items: durationOptions.map((duration) {
                        return DropdownMenuItem<String>(
                          value: duration,
                          child: Text(duration),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedDuration = value;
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
    );
  }

  @override
  void dispose() {
    _planNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final buttonPadding = width < 600
        ? AppSpacing.mobileSmallSpace
        : width < 1024
        ? AppSpacing.tabletSmallSpace
        : AppSpacing.webSmallSpace;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: ResponsiveText(
          text: 'Edit Rehabilitation Plan',
          type: AppTextType.sectionHeading,
        ),
      ),
      body: SafeArea(
        child: isScreenLoading
            ? const Center(child: CircularProgressIndicator())
            : screenError != null
            ? Center(child: Text(screenError!))
            : Consumer<PatientProvider>(
                builder: (context, patientProvider, child) {
                  if (patientProvider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (patientProvider.patient == null) {
                    return Center(
                      child: Text(
                        patientProvider.errorMessage ??
                            'Patient details unavailable.',
                      ),
                    );
                  }

                  final patientDetails = {
                    'fullName': patientProvider.patient!.fullName,
                    'gender': patientProvider.patient!.gender,
                    'profilePicture': patientProvider.patient!.profilePicture,
                    'dateofbirth': patientProvider.patient!.dateofbirth,
                  };

                  return SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ResponsiveGap(
                            mobile: AppSpacing.mobileMediumSpace,
                            tablet: AppSpacing.tabletMediumSpace,
                            web: AppSpacing.webMediumSpace,
                          ),
                          _buildPatientInformationCard(
                            patientData: patientDetails,
                          ),
                          ResponsiveGap(
                            mobile: AppSpacing.mobileSmallSpace,
                            tablet: AppSpacing.tabletSmallSpace,
                            web: AppSpacing.webSmallSpace,
                          ),
                          _buildPlanDetailsCard(),
                          ResponsiveGap(
                            mobile: AppSpacing.mobileSmallSpace,
                            tablet: AppSpacing.tabletSmallSpace,
                            web: AppSpacing.webSmallSpace,
                          ),
                          const SizedBox(height: 16),

                          EditPlanExercisesCard(
                            exercises: editedExercises,
                            onExercisesChanged: (updatedExercises) {
                              editedExercises = List<PlanExercise>.from(
                                updatedExercises,
                              );
                            },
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
                          ResponsiveGap(
                            mobile: AppSpacing.mobileLargeSpace,
                            tablet: AppSpacing.tabletLargeSpace,
                            web: AppSpacing.webLargeSpace,
                          ),
                          // We will add the Plan Details and Exercises cards here.
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: AppButtonTheme.primary(
                                horizontalPadding: buttonPadding,
                              ),
                              onPressed:
                                  context
                                      .watch<RehabPlanProvider>()
                                      .isProcessing
                                  ? null
                                  : _saveChanges,
                              child:
                                  context
                                      .watch<RehabPlanProvider>()
                                      .isProcessing
                                  ? CircularProgressIndicator(
                                      color: AppColors.primaryColor,
                                      strokeWidth: 2,
                                    )
                                  : ResponsiveText(
                                      text: 'Save Changes',
                                      type: AppTextType.button,
                                      customStyle:
                                          CommonTextStyles.primaryButton,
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
                  );
                },
              ),
      ),
    );
  }
}
