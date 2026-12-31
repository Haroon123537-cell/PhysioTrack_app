import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/bottom_bar.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/Routing/auth_routes.dart';
import 'package:physiotrack_app/core/theme/app%20button_theme.dart';
import 'package:physiotrack_app/core/theme/app_card_theme.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Data%20Layer/Data%20Sources/firestore_connection_request_data_source.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Data%20Layer/Data%20Sources/firestore_user_data_source.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Data%20Layer/Repositories/connection_request_repository_impl.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Data%20Layer/Repositories/physiotherapist_repository_impl.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Entities/patient_activity_entity.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/get_physios.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/send_connection_request.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/notification_provider.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/patient_activity_provider.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Screens/patient_notification_screen.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Widgets/patient_progress_popup.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Widgets/request_physio_popup.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Usecase/get_user_data.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Entities/rehab_plan.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Providers/rehab_plan_provider.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class PatientHomeScreen extends StatefulWidget {
  const PatientHomeScreen({super.key});

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen> {
  static const patientNavItems = [
    BottomNavItem(label: 'Home', icon: Icons.home_outlined),
    BottomNavItem(label: 'Plans', icon: Icons.assignment_outlined),
    BottomNavItem(label: 'Progress', icon: Icons.bar_chart_outlined),
    BottomNavItem(label: 'Profile', icon: Icons.person),
  ];
  late final GetPhysiotherapists _getPhysiotherapists;
  String patientName = 'Patient';
  RehabPlanProvider? _rehabPlanProvider;
  final ScrollController _scroll = ScrollController();
  PatientActivityProvider? _patientActivityProvider;

  @override
  void initState() {
    super.initState();
    _loadPatientName();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final patientId = FirebaseAuth.instance.currentUser?.uid;

      _patientActivityProvider = context.read<PatientActivityProvider>();

      _patientActivityProvider!.listenToPatientActivities(patientId!);

      if (patientId != null) {
        _rehabPlanProvider = context.read<RehabPlanProvider>();
        _rehabPlanProvider!.listenToPatientPlans(patientId: patientId!);
      }
    });

    final dataSource = PhysiotherapistDataSource(
      firestore: FirebaseFirestore.instance,
    );

    final repository = PhysiotherapistRepositoryImpl(
      physiotherapistDataSource: dataSource,
    );

    _getPhysiotherapists = GetPhysiotherapists(repository);
  }

  Map<String, int> _calculateTodayProgress(
    List<PatientActivityEntity> activities,
  ) {
    final todaysExercises = _getTodaysExercises();

    final totalExercises = todaysExercises.length;

    if (totalExercises == 0) {
      return {'completed': 0, 'total': 0, 'percentage': 0};
    }

    final now = DateTime.now();

    final todayActivities = activities.where((activity) {
      return activity.isCompleted &&
          activity.completedAt.year == now.year &&
          activity.completedAt.month == now.month &&
          activity.completedAt.day == now.day;
    });

    final todaysExerciseIds = todaysExercises
        .map((exercise) => exercise.exerciseId)
        .toSet();

    final completedExerciseIds = todayActivities
        .where((activity) => todaysExerciseIds.contains(activity.exerciseId))
        .map((activity) => activity.exerciseId)
        .toSet();

    final completedExercises = completedExerciseIds.length;

    final percentage = (completedExercises / totalExercises * 100).round();

    return {
      'completed': completedExercises,
      'total': totalExercises,
      'percentage': percentage,
    };
  }

  Future<void> _loadPatientName() async {
    final getCurrentUser = context.read<GetCurrentUser>();

    final user = await getCurrentUser();

    if (!mounted) return;

    if (user != null) {
      setState(() {
        patientName = user.fullName;
      });
    }
  }

  List<PlanExercise> _getTodaysExercises() {
    final plans = _rehabPlanProvider?.patientPlans ?? [];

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

    return plans
        .where((plan) => plan.status.toLowerCase() == 'active')
        .expand((plan) => plan.exercises)
        .where((exercise) => exercise.scheduledDays.contains(today))
        .toList();
  }

  Widget _buildTodaysExercises() {
    final double width = MediaQuery.of(context).size.width;

    return Consumer<RehabPlanProvider>(
      builder: (context, provider, child) {
        if (provider.patientPlansLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.patientPlansErrorMessage != null) {
          return ResponsiveText(
            text: provider.patientPlansErrorMessage!,
            type: AppTextType.body,
          );
        }

        if (provider.patientPlans.isEmpty) {
          return ResponsiveText(
            text: 'No rehabilitation plan assigned yet.',
            type: AppTextType.body,
          );
        }

        final exercises = _getTodaysExercises();

        if (exercises.isEmpty) {
          return ResponsiveText(
            text: 'Today is your rest day. Take time to recover!',
            type: AppTextType.smallBody,
          );
        }

        return Column(
          children: exercises.map((exercise) {
            return SizedBox(
              width: double.infinity,
              child: Card(
                color: AppColors.backgroundColor,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Exercise title and completion indicator
                      Row(
                        children: [
                          Expanded(
                            child: ResponsiveText(
                              text: exercise.name,
                              type: AppTextType.cardTitle,
                            ),
                          ),

                          // Completion indicator
                        ],
                      ),

                      // Exercise instructions
                      ResponsiveText(
                        text: exercise.instructions,
                        type: AppTextType.smallBody,
                      ),

                      ResponsiveGap(
                        mobile: AppSpacing.mobileSmallSpace,
                        tablet: AppSpacing.tabletSmallSpace,
                        web: AppSpacing.webSmallSpace,
                      ),

                      // Exercise targets and video link
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: width < 600
                            ? AppSpacing.mobileMediumSpace
                            : width < 1024
                            ? AppSpacing.tabletMediumSpace
                            : AppSpacing.webMediumSpace,

                        runSpacing: width < 600
                            ? AppSpacing.mobileSmallSpace
                            : width < 1024
                            ? AppSpacing.tabletSmallSpace
                            : AppSpacing.webSmallSpace,
                        children: [
                          // Sets
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.layers_outlined,
                                color: AppColors.secondaryColor,
                                size: AppDimensions.inputIconSize(width),
                              ),
                              ResponsiveGap(
                                mobile: AppSpacing.mobileVerySmallSpace,
                                tablet: AppSpacing.tabletVerySmallSpace,
                                web: AppSpacing.webVerySmallSpace,
                                axis: Axis.horizontal,
                              ),
                              ResponsiveText(
                                text: '${exercise.sets} Sets',
                                type: AppTextType.smallBody,
                              ),
                            ],
                          ),

                          // Repetitions
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.autorenew,
                                color: AppColors.secondaryColor,
                                size: AppDimensions.inputIconSize(width),
                              ),
                              ResponsiveGap(
                                mobile: AppSpacing.mobileVerySmallSpace,
                                tablet: AppSpacing.tabletVerySmallSpace,
                                web: AppSpacing.webVerySmallSpace,
                                axis: Axis.horizontal,
                              ),
                              ResponsiveText(
                                text: '${exercise.reps} Reps',
                                type: AppTextType.smallBody,
                              ),
                            ],
                          ),

                          // Hold duration
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.timer_outlined,
                                color: AppColors.secondaryColor,
                                size: AppDimensions.inputIconSize(width),
                              ),
                              ResponsiveGap(
                                mobile: AppSpacing.mobileVerySmallSpace,
                                tablet: AppSpacing.tabletVerySmallSpace,
                                web: AppSpacing.webVerySmallSpace,
                                axis: Axis.horizontal,
                              ),
                              ResponsiveText(
                                text: '${exercise.holdDuration} sec',
                                type: AppTextType.smallBody,
                              ),
                            ],
                          ),

                          // Video demonstration
                          if (exercise.videoUrl.isNotEmpty)
                            InkWell(
                              onTap: () async {
                                final uri = Uri.tryParse(exercise.videoUrl);

                                if (uri != null &&
                                    (uri.scheme == 'https' ||
                                        uri.scheme == 'http')) {
                                  await launchUrl(
                                    uri,
                                    mode: LaunchMode.externalApplication,
                                  );
                                }
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.play_circle_outline,
                                    color: AppColors.secondaryColor,
                                    size: AppDimensions.buttonIconSize(width),
                                  ),
                                  ResponsiveGap(
                                    mobile: AppSpacing.mobileVerySmallSpace,
                                    tablet: AppSpacing.tabletVerySmallSpace,
                                    web: AppSpacing.webVerySmallSpace,
                                    axis: Axis.horizontal,
                                  ),
                                  ResponsiveText(
                                    text: 'Watch Video',
                                    type: AppTextType.body,
                                    customStyle: const TextStyle(
                                      color: AppColors.secondaryColor,
                                      //fontWeight: FontWeight.w600,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                  ResponsiveGap(
                                    mobile: AppSpacing.mobileVerySmallSpace,
                                    tablet: AppSpacing.tabletVerySmallSpace,
                                    web: AppSpacing.webVerySmallSpace,
                                    axis: Axis.horizontal,
                                  ),
                                  Icon(
                                    Icons.open_in_new,
                                    color: AppColors.secondaryColor,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildTodaysProgress() {
    return Consumer2<RehabPlanProvider, PatientActivityProvider>(
      builder: (context, rehabProvider, activityProvider, child) {
        final progress = _calculateTodayProgress(
          activityProvider.patientActivities,
        );

        final totalExercises = progress['total'] ?? 0;
        final percentage = progress['percentage'] ?? 0;

        // Don't show progress card on rest days.
        if (totalExercises == 0) {
          return const SizedBox.shrink();
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Progress heading
                ResponsiveText(
                  text: "Today's Progress",
                  type: AppTextType.cardTitle,
                ),

                ResponsiveGap(
                  mobile: AppSpacing.mobileMediumSpace,
                  tablet: AppSpacing.tabletMediumSpace,
                  web: AppSpacing.webMediumSpace,
                ),
                // Progress bar and percentage
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: percentage / 100,
                          minHeight: 10,
                          backgroundColor: AppColors.borderColor,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primaryColor,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 14),

                    ResponsiveText(
                      text: '$percentage%',
                      type: AppTextType.body,
                      customStyle: const TextStyle(
                        color: AppColors.secondaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;

    final buttonPadding = width < 600
        ? AppSpacing.mobileLargeSpace
        : width < 1024
        ? AppSpacing.tabletLargeSpace
        : AppSpacing.webLargeSpace;
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceColor,
        centerTitle: true,
        title: Image.asset('assets/images/green_wellness_logo.png', height: 50),
        actions: [
          IconButton(
            onPressed: () {
              AppRoutes.toNotifications(
                context,
                builder: (context) => const PatientNotificationScreen(),
              );
            },
            icon: Icon(
              Icons.notifications_none_outlined,
              size: AppDimensions.dashboardIconSize(width),
            ),
          ),
          SizedBox(width: 10),
        ],
      ),
      body: SafeArea(
        child: Scrollbar(
          controller: _scroll,
          thumbVisibility: false,
          child: SingleChildScrollView(
            controller: _scroll,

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
                  Row(
                    children: [
                      ResponsiveText(
                        text: 'Welcome, $patientName ',
                        type: AppTextType.mainHeading,
                      ),
                      const SizedBox(width: 8),
                      Image.asset(
                        'assets/images/hand_image.png',
                        width: AppDimensions.dashboardIconSize(
                          MediaQuery.of(context).size.width,
                        ),
                        height: AppDimensions.dashboardIconSize(
                          MediaQuery.of(context).size.width,
                        ),
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),
                  ResponsiveText(
                    text: "Let's stay consistent with your recovery",
                    type: AppTextType.body,
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileMediumSpace,
                    tablet: AppSpacing.tabletMediumSpace,
                    web: AppSpacing.webMediumSpace,
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: Card(
                      color: AppCardTheme.theme.color,
                      surfaceTintColor: AppCardTheme.theme.surfaceTintColor,
                      elevation: AppCardTheme.theme.elevation,
                      shadowColor: AppCardTheme.theme.shadowColor,
                      margin: AppCardTheme.theme.margin,
                      shape: AppCardTheme.theme.shape,
                      clipBehavior: AppCardTheme.theme.clipBehavior,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: width < 600
                              ? AppSpacing.mobileMediumSpace
                              : width < 1024
                              ? AppSpacing.tabletMediumSpace
                              : AppSpacing.webMediumSpace,
                          vertical: width < 600
                              ? AppSpacing.mobileMediumSpace
                              : width < 1024
                              ? AppSpacing.tabletMediumSpace
                              : AppSpacing.webMediumSpace,
                        ),
                        child: Row(
                          children: [
                            // Physiotherapist Avatar
                            CircleAvatar(
                              radius: width < 600
                                  ? 24
                                  : width < 1024
                                  ? 28
                                  : 30,
                              backgroundColor: AppColors.backgroundColor,
                              child: Icon(
                                Icons.medical_services_outlined,
                                color: AppColors.primaryColor,
                                size: AppDimensions.dashboardIconSize(width),
                              ),
                            ),

                            ResponsiveGap(
                              mobile: AppSpacing.mobileMediumSpace,
                              tablet: AppSpacing.tabletMediumSpace,
                              web: AppSpacing.webMediumSpace,
                              axis: Axis.horizontal,
                            ),

                            // Text Content
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ResponsiveText(
                                    text:
                                        'Get Connected with a Physiotherapist',
                                    type: AppTextType.cardTitle,
                                  ),

                                  ResponsiveGap(
                                    mobile: AppSpacing.mobileVerySmallSpace,
                                    tablet: AppSpacing.tabletVerySmallSpace,
                                    web: AppSpacing.webVerySmallSpace,
                                  ),
                                  ResponsiveText(
                                    text: 'Send a request to your physiotherapist to\nget a personalized rehabilitation plan.',
                                    type: AppTextType.smallBody,
                                  ),
                                ],
                              ),
                            ),

                            ResponsiveGap(
                              mobile: AppSpacing.mobileSmallSpace,
                              tablet: AppSpacing.tabletSmallSpace,
                              web: AppSpacing.webSmallSpace,
                              axis: Axis.horizontal,
                            ),

                            // Request Physiotherapist Button
                            ElevatedButton.icon(
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (context) => RequestPhysiotherapistPopup(
                                    getPhysiotherapists: _getPhysiotherapists,
                                    sendConnectionRequest: SendConnectionRequest(
                                      repository: ConnectionRequestRepositoryImpl(
                                        dataSource:
                                            FirestoreConnectionRequestDataSource(),
                                      ),
                                    ),
                                    createNotification: context
                                        .read<NotificationProvider>()
                                        .createNotificationUseCase,
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.person_add_alt_1,
                                size: 18,
                              ),
                              label: ResponsiveText(
                                text: 'Request\nPhysiotherapist',
                                type: AppTextType.button,
                                customStyle: TextStyle(
                                  color: AppColors.surfaceColor,
                                ),
                                textAlign: TextAlign.justify,
                              ),
                              style: AppButtonTheme.primary(
                                height: AppDimensions.mediumButtonHeight,
                                horizontalPadding:
                                    AppButtonTheme.horizontalPaddingForWidth(
                                      width,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),
                  _buildTodaysProgress(),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileSmallSpace,
                    tablet: AppSpacing.tabletSmallSpace,
                    web: AppSpacing.webSmallSpace,
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: Card(
                      color: AppCardTheme.theme.color,
                      surfaceTintColor: AppCardTheme.theme.surfaceTintColor,
                      elevation: AppCardTheme.theme.elevation,
                      shadowColor: AppCardTheme.theme.shadowColor,
                      margin: AppCardTheme.theme.margin,
                      shape: AppCardTheme.theme.shape,
                      clipBehavior: AppCardTheme.theme.clipBehavior,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: width < 600
                              ? AppSpacing.mobileMediumSpace
                              : width < 1024
                              ? AppSpacing.tabletMediumSpace
                              : AppSpacing.webMediumSpace,
                          vertical: width < 600
                              ? AppSpacing.mobileMediumSpace
                              : width < 1024
                              ? AppSpacing.tabletMediumSpace
                              : AppSpacing.webMediumSpace,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ResponsiveText(
                              text: "Today's Exercises",
                              type: AppTextType.cardTitle,
                            ),
                            ResponsiveGap(
                              mobile: AppSpacing.mobileSmallSpace,
                              tablet: AppSpacing.tabletSmallSpace,
                              web: AppSpacing.webSmallSpace,
                            ),
                            _buildTodaysExercises(),
                          ],
                        ),
                      ),
                    ),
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
                      onPressed: () {
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (context) => SendTodayProgressPopup(
                            plans: _rehabPlanProvider?.patientPlans ?? [],
                          ),
                        );
                      },
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon((Icons.send_outlined)),
                          SizedBox(width: 10),
                          ResponsiveText(
                            text: "Send today's progress",
                            type: AppTextType.button,
                            customStyle: CommonTextStyles.primaryButton,
                          ),
                        ],
                      ),
                    ),
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileVeryLargeSpace,
                    tablet: AppSpacing.tabletVeryLargeSpace,
                    web: AppSpacing.webVeryLargeSpace,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNavigationBar(
        items: patientNavItems,
        selectedIndex: 0,
        onItemSelected: (index) {
          if (index == 1) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/patient_plan_screen',
              (route) => false,
            );
          } else if (index == 0) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/patient_home_screen',
              (route) => false,
            );
          } else if (index == 3) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/patient_profile',
              (route) => false,
            );
          }
        },
      ),
    );
  }
}
