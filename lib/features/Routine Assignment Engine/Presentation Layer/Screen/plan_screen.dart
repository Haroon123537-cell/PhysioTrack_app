import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/bottom_bar.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Screens/physio_dashboard_screen.dart';
import 'package:physiotrack_app/features/Profile%20Management/Presentation%20Layer/screens/physio_profile_screen.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Providers/rehab_plan_provider.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Screen/edit_plan_screen.dart';
import 'package:provider/provider.dart';

class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  int selectedFilter = 0;
  final TextEditingController _search = TextEditingController();
  final ScrollController _scroll = ScrollController();
  static const patientNavItems = [
    BottomNavItem(label: 'Home', icon: Icons.home_outlined),
    BottomNavItem(label: 'Plans', icon: Icons.assignment_outlined),
    BottomNavItem(label: 'Library', icon: Icons.bar_chart_outlined),
    BottomNavItem(label: 'Profile', icon: Icons.person),
  ];
  RehabPlanProvider? _rehabPlanProvider;

  final Map<String, String> _patientNames = {};
  final Set<String> _loadingPatientIds = {};

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final physiotherapistId = FirebaseAuth.instance.currentUser?.uid;

      if (physiotherapistId == null) return;

      _rehabPlanProvider = context.read<RehabPlanProvider>();

      _rehabPlanProvider!.addListener(_handlePlanUpdates);

      _rehabPlanProvider!.listenToPhysiotherapistPlans(physiotherapistId);

      _handlePlanUpdates();
    });
  }

  void _handlePlanUpdates() {
    if (!mounted || _rehabPlanProvider == null) return;

    final plans = _rehabPlanProvider!.physiotherapistPlans;

    for (final plan in plans) {
      if (_patientNames.containsKey(plan.patientId) ||
          _loadingPatientIds.contains(plan.patientId)) {
        continue;
      }

      _fetchPatientName(plan.patientId);
    }
  }

  Future<void> _fetchPatientName(String patientId) async {
    _loadingPatientIds.add(patientId);

    try {
      final document = await FirebaseFirestore.instance
          .collection('users')
          .doc(patientId)
          .get();

      final data = document.data();

      if (mounted) {
        setState(() {
          _patientNames[patientId] = data?['fullName']?.toString() ?? 'Patient';
        });
      }
    } catch (e) {
      debugPrint('Patient name fetch error: $e');

      if (mounted) {
        setState(() {
          _patientNames[patientId] = 'Patient';
        });
      }
    } finally {
      _loadingPatientIds.remove(patientId);
    }
  }

  String _formatPlanDate(DateTime? date) {
    if (date == null) return 'Date unavailable';

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Widget _buildPlansList() {
    return Consumer<RehabPlanProvider>(
      builder: (context, provider, child) {
        if (provider.physiotherapistPlansLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.physiotherapistPlansErrorMessage != null) {
          return Center(
            child: ResponsiveText(
              text: provider.physiotherapistPlansErrorMessage!,
              type: AppTextType.body,
            ),
          );
        }

        final plans = provider.physiotherapistPlans;

        if (plans.isEmpty) {
          return Center(
            child: ResponsiveText(
              text: 'No rehabilitation plans found.',
              type: AppTextType.body,
            ),
          );
        }

        final searchQuery = _search.text.trim().toLowerCase();

        final filteredPlans = plans.where((plan) {
          final patientName = (_patientNames[plan.patientId] ?? '')
              .toLowerCase();

          final planName = plan.planName.toLowerCase();

          return patientName.contains(searchQuery) ||
              planName.contains(searchQuery);
        }).toList();

        if (filteredPlans.isEmpty) {
          return Center(
            child: ResponsiveText(
              text: 'No matching rehabilitation plans found.',
              type: AppTextType.body,
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filteredPlans.length,
          itemBuilder: (context, index) {
            final plan = filteredPlans[index];

            final patientName = _patientNames[plan.patientId] ?? 'Loading...';

            final isActive = plan.status.toLowerCase() == 'active';

            return InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditPlanScreen(planId: plan.id),
                  ),
                );
              },
              child: Card(
                color: AppColors.surfaceColor,
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(color: Color(0xFFD5E2DF)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      // Patient avatar
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: AppColors.backgroundColor,
                        child: Icon(
                          Icons.person_outline,
                          size: 30,
                          color: AppColors.primaryColor,
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Patient and plan information
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ResponsiveText(
                              text: patientName,
                              type: AppTextType.cardTitle,
                            ),

                            ResponsiveGap(
                              mobile: AppSpacing.mobileVerySmallSpace,
                              tablet: AppSpacing.tabletVerySmallSpace,
                              web: AppSpacing.webVerySmallSpace,
                            ),

                            ResponsiveText(
                              text: plan.planName,
                              type: AppTextType.body,
                            ),

                            ResponsiveGap(
                              mobile: AppSpacing.mobileSmallSpace,
                              tablet: AppSpacing.tabletSmallSpace,
                              web: AppSpacing.webSmallSpace,
                            ),

                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 17,
                                  color: AppColors.secondaryColor,
                                ),

                                const SizedBox(width: 7),

                                Expanded(
                                  child: ResponsiveText(
                                    text:
                                        'Assigned: ${_formatPlanDate(plan.assignedAt)}',
                                    type: AppTextType.smallBody,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Status and exercise count
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? const Color(0xFFE8F7F4)
                                  : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: ResponsiveText(
                              text: plan.status,
                              type: AppTextType.body,
                              customStyle: TextStyle(
                                color: isActive
                                    ? AppColors.primaryColor
                                    : Colors.grey.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                          ResponsiveGap(
                            mobile: AppSpacing.mobileSmallSpace,
                            tablet: AppSpacing.tabletSmallSpace,
                            web: AppSpacing.webSmallSpace,
                          ),
                          ResponsiveText(
                            text: '${plan.exercises.length} Exercises',
                            type: AppTextType.smallBody,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    super.dispose();
    _search.dispose();
    _scroll.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: ResponsiveText(
          text: 'PhysioTrack',
          type: AppTextType.sectionHeading,
          customStyle: TextStyle(color: Color(0xff1985cb)),
        ),
      ),

      body: SafeArea(
        child: Scrollbar(
          thumbVisibility: true,
          controller: _scroll,
          child: SingleChildScrollView(
            controller: _scroll,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  ResponsiveGap(
                    mobile: AppSpacing.mobileLargeSpace,
                    tablet: AppSpacing.tabletLargeSpace,
                    web: AppSpacing.webLargeSpace,
                  ),
                  ResponsiveText(
                    text: 'Rehabilitation Plans',
                    type: AppTextType.mainHeading,
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),
                  ResponsiveText(
                    text: 'Manage and update plans for your patients',
                    type: AppTextType.body,
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileMediumSpace,
                    tablet: AppSpacing.tabletMediumSpace,
                    web: AppSpacing.webMediumSpace,
                  ),
                  TextField(
                    controller: _search,
                    onChanged: (value) {
                      setState(() {});
                    },
                    decoration: InputDecoration(
                      hintText: 'Search plans by patient name or plan name...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: AppColors.surfaceColor,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(color: Color(0xFFD5E2DF)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(color: Color(0xFFD5E2DF)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(color: AppColors.primaryColor),
                      ),
                    ),
                  ),
                  ResponsiveGap(
                    mobile: AppSpacing.mobileMediumSpace,
                    tablet: AppSpacing.tabletMediumSpace,
                    web: AppSpacing.webMediumSpace,
                  ),
                  _buildPlansList(),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNavigationBar(
        items: patientNavItems,
        selectedIndex: 1,
        onItemSelected: (index) {
          if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: ((context) => PlanScreen())),
            );
          } else if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: ((context) => PhysioDashboardScreen()),
              ),
            );
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: ((context) => PhysioProfileScreen())),
            );
          }
        },
      ),
    );
  }
}
