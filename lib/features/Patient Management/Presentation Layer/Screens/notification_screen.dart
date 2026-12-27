import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/confirmation_dialog.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Entities/connection_request.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/connection_request_provider.dart';
import 'package:provider/provider.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  int selectedTab = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = FirebaseAuth.instance.currentUser?.uid;

      if (userId != null) {
        context.read<ConnectionRequestProvider>().listenToRequests(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceColor,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/physio_dashboard',
              (route) => false,
            );
          },
          icon: const Icon(Icons.arrow_back, color: AppColors.textColor),
        ),

        title: Image.asset(
          'assets/images/physiotrack_motion_logo.png',
          height: 50,
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          ResponsiveGap(
            mobile: AppSpacing.mobileMediumSpace,
            tablet: AppSpacing.tabletMediumSpace,
            web: AppSpacing.webMediumSpace,
          ),
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ResponsiveText(
                        text: 'Your Notifications',
                        type: AppTextType.mainHeading,
                      ),
                      ResponsiveGap(
                        mobile: AppSpacing.mobileVerySmallSpace,
                        tablet: AppSpacing.tabletVerySmallSpace,
                        web: AppSpacing.webVerySmallSpace,
                      ),
                      ResponsiveText(
                        text: 'Stay updated with your patient requests.',
                        type: AppTextType.body,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.notifications_active_outlined,
                  color: AppColors.primaryColor,
                  size: 28,
                ),
              ],
            ),
          ),

          ResponsiveGap(
            mobile: AppSpacing.mobileMediumSpace,
            tablet: AppSpacing.tabletMediumSpace,
            web: AppSpacing.webMediumSpace,
          ),

          // Tabs
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _buildTab(
                  'Requests (${context.watch<ConnectionRequestProvider>().requests.length})',
                  0,
                ),
                const SizedBox(width: 20),
                _buildTab('All Notifications', 1),
              ],
            ),
          ),

          ResponsiveGap(
            mobile: AppSpacing.mobileSmallSpace,
            tablet: AppSpacing.tabletSmallSpace,
            web: AppSpacing.webSmallSpace,
          ),

          Expanded(child: _buildNotificationContent()),
        ],
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = selectedTab == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTab = index;
        });
      },
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? AppColors.primaryColor : Colors.grey,
            ),
          ),
          ResponsiveGap(
            mobile: AppSpacing.mobileVerySmallSpace,
            tablet: AppSpacing.tabletVerySmallSpace,
            web: AppSpacing.webVerySmallSpace,
          ),
          if (isSelected)
            Container(
              height: 3,
              width: 65,
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNotificationContent() {
    return Consumer<ConnectionRequestProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.errorMessage != null) {
          return Center(child: Text(provider.errorMessage!));
        }

        if (provider.requests.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          itemCount: provider.requests.length,
          itemBuilder: (context, index) {
            final request = provider.requests[index];

            return _buildRequestCard(request);
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.notifications_none_rounded,
              size: 75,
              color: AppColors.primaryColor.withValues(alpha: 0.6),
            ),
            ResponsiveGap(
              mobile: AppSpacing.mobileSmallSpace,
              tablet: AppSpacing.tabletSmallSpace,
              web: AppSpacing.webSmallSpace,
            ),
            ResponsiveText(
              text: 'No notifications yet',
              type: AppTextType.sectionHeading,
              customStyle: const TextStyle(color: AppColors.textColor),
            ),
            ResponsiveGap(
              mobile: AppSpacing.mobileSmallSpace,
              tablet: AppSpacing.tabletSmallSpace,
              web: AppSpacing.webSmallSpace,
            ),
            ResponsiveText(
              text:
                  'When patients send you requests, '
                  'you will see them here.',
              type: AppTextType.body,
              customStyle: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestCard(ConnectionRequest request) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: context.read<ConnectionRequestProvider>().fetchPatientDetails(
        request.patientId,
      ),
      builder: (context, snapshot) {
        // Loading patient details
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        // Show the actual Firestore error
        if (snapshot.hasError) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Unable to load patient details: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        // Patient document not found
        if (!snapshot.hasData || snapshot.data == null) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Patient profile not found.',
                style: TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        final patient = snapshot.data!;

        final name = (patient['fullName'] ?? 'Unknown Patient').toString();

        final email = (patient['email'] ?? 'No email').toString();

        final phone = (patient['phoneNumber'] ?? 'No phone number').toString();

        return _buildPatientRequestCard(request, name, email, phone);
      },
    );
  }

  Widget _buildPatientRequestCard(
    ConnectionRequest request,
    String name,
    String email,
    String phone,
  ) {
    return Card(
      color: AppColors.surfaceColor,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: AppColors.backgroundColor,
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: const TextStyle(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ResponsiveText(
                        text: name,
                        type: AppTextType.sectionHeading,
                      ),
                      ResponsiveText(
                        text: 'Patient',
                        type: AppTextType.smallBody,
                        customStyle: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                ResponsiveText(
                  text: request.createdAt.toLocal().toString().split('.')[0],
                  type: AppTextType.smallBody,
                  customStyle: const TextStyle(color: Colors.grey),
                ),
                IconButton(
                  onPressed: () async {
                    final confirmed = await ConfirmationDialog.show(
                      context,
                      title: 'Delete Request',
                      message: 'Are you sure you want to delete this patient\'s request?',
                      supportingMessage: 'This request will be permanently deleted and cannot be recovered.',
                      confirmText: 'Yes, Delete',
                      cancelText: 'No',
                      icon: Icons.delete_outline_rounded,
                    );

                    if (confirmed != true || !mounted) return;

                    try {
                      final physiotherapistId =
                          FirebaseAuth.instance.currentUser?.uid;

                      if (physiotherapistId == null) {
                        throw Exception(
                          'You must be signed in to delete a request.',
                        );
                      }

                      await context
                          .read<ConnectionRequestProvider>()
                          .deletePendingRequest(
                            requestId: request.id,
                            physiotherapistId: physiotherapistId,
                          );

                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: AppColors.secondaryColor,
                          content: ResponsiveText(
                            text: 'Patient request has been deleted successfully.',
                            type: AppTextType.smallBody,
                            customStyle: TextStyle(
                              color: AppColors.surfaceColor,
                            ),
                          ),
                        ),
                      );
                    } catch (e) {
                      if (!mounted) return;

                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text('Error: $e')));
                    }
                  },
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.red,
                    size: AppDimensions.inputIconSize(
                      MediaQuery.of(context).size.width,
                    ),
                  ),
                  tooltip: 'Delete request',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),

            ResponsiveGap(
              mobile: AppSpacing.mobileMediumSpace,
              tablet: AppSpacing.tabletMediumSpace,
              web: AppSpacing.webMediumSpace,
            ),

            Text.rich(
              TextSpan(
                style: const TextStyle(
                  color: AppColors.textColor,
                  fontSize: 14,
                  height: 1.5,
                ),
                children: [
                  TextSpan(
                    text: '$name ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const TextSpan(
                    text:
                        'has requested to connect with you for '
                        'physiotherapy treatment related to ',
                  ),
                  TextSpan(
                    text: request.condition,
                    style: const TextStyle(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
            ),

            ResponsiveGap(
              mobile: AppSpacing.mobileSmallSpace,
              tablet: AppSpacing.tabletSmallSpace,
              web: AppSpacing.webSmallSpace,
            ),

            _buildDetailRow(Icons.email_outlined, email),

            ResponsiveGap(
              mobile: AppSpacing.mobileVerySmallSpace,
              tablet: AppSpacing.tabletVerySmallSpace,
              web: AppSpacing.webVerySmallSpace,
            ),

            _buildDetailRow(Icons.phone_outlined, phone),

            ResponsiveGap(
              mobile: AppSpacing.mobileMediumSpace,
              tablet: AppSpacing.tabletMediumSpace,
              web: AppSpacing.webMediumSpace,
            ),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final confirmed = await ConfirmationDialog.show(
                        context,
                        title: 'Reject Request',
                        message: 'Are you sure you want to reject this patient\'s request?',
                        supportingMessage:
                            'The patient will be notified about your decision.',
                        confirmText: 'Yes, Reject',
                        cancelText: 'No',
                        icon: Icons.cancel_outlined,
                      );

                      if (confirmed != true || !mounted) return;

                      try {
                        final physiotherapistId =
                            FirebaseAuth.instance.currentUser?.uid;

                        if (physiotherapistId == null) {
                          throw Exception(
                            'You must be signed in to reject a request.',
                          );
                        }

                        await context
                            .read<ConnectionRequestProvider>()
                            .updateRequestStatus(
                              requestId: request.id,
                              physiotherapistId: physiotherapistId,
                              status: 'rejected',
                            );

                        if (!mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: AppColors.secondaryColor,
                            content: ResponsiveText(
                              text: 'Patient request has been rejected successfully.',
                              type: AppTextType.smallBody,
                              customStyle: TextStyle(
                                color: AppColors.surfaceColor,
                              ),
                            ),
                          ),
                        );
                      } catch (e) {
                        if (!mounted) return;

                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text('Error: $e')));
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      minimumSize: const Size(double.infinity, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: ResponsiveText(
                      text: 'Reject',
                      type: AppTextType.button,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      try {
                        final physiotherapistId =
                            FirebaseAuth.instance.currentUser?.uid;
                        if (physiotherapistId == null) {
                          throw Exception(
                            'You must be signed in to accept a request.',
                          );
                        }

                        await context
                            .read<ConnectionRequestProvider>()
                            .updateRequestStatus(
                              requestId: request.id,
                              physiotherapistId: physiotherapistId,
                              status: 'accepted',
                            );

                        // ignore: use_build_context_synchronously
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppColors.secondaryColor,
                            content: ResponsiveText(
                              text: 'Patient request accepted.',
                              type: AppTextType.smallBody,
                              customStyle: TextStyle(
                                color: AppColors.surfaceColor,
                              ),
                            ),
                          ),
                        );
                      } catch (e) {
                        // ignore: use_build_context_synchronously
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text('Error: $e')));
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 44),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: ResponsiveText(
                      text: 'Accept',
                      type: AppTextType.button,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primaryColor),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: AppColors.textColor, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
