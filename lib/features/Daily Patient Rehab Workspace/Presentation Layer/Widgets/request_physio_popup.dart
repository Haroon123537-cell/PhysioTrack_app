import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app%20button_theme.dart';

import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Entities/connection_request.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Entities/notification_entity.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/create_notification.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/send_connection_request.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Widgets/condition_popup.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Entities/user.dart';

import 'package:physiotrack_app/features/Daily Patient Rehab Workspace/Domain Layer/Usecase/get_physios.dart';

import 'dart:convert';

import 'package:http/http.dart' as http;

class RequestPhysiotherapistPopup extends StatefulWidget {
  final GetPhysiotherapists getPhysiotherapists;
  final SendConnectionRequest sendConnectionRequest;
  final CreateNotification createNotification;

  const RequestPhysiotherapistPopup({
    super.key,
    required this.getPhysiotherapists,
    required this.sendConnectionRequest,
    required this.createNotification,
  });

  @override
  State<RequestPhysiotherapistPopup> createState() =>
      _RequestPhysiotherapistPopupState();
}

class _RequestPhysiotherapistPopupState
    extends State<RequestPhysiotherapistPopup> {
  late Future<List<AppUser>> physiotherapistsFuture;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    physiotherapistsFuture = widget.getPhysiotherapists();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scrollbar(
        controller: _scrollController,
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Container(
            height: MediaQuery.of(context).size.height * 0.85,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: AppColors.backgroundColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 70,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                ResponsiveGap(
                  mobile: AppSpacing.mobileMediumSpace,
                  tablet: AppSpacing.tabletMediumSpace,
                  web: AppSpacing.webMediumSpace,
                ),

                Row(
                  children: [
                    Expanded(
                      child: ResponsiveText(
                        text: 'Request a Physiotherapist',
                        type: AppTextType.mainHeading,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),

                ResponsiveGap(
                  mobile: AppSpacing.mobileSmallSpace,
                  tablet: AppSpacing.tabletSmallSpace,
                  web: AppSpacing.webSmallSpace,
                ),
                ResponsiveText(
                  text: 'Choose a verified physiotherapist based on your condition and specialization.',
                  type: AppTextType.body,
                ),
                ResponsiveGap(
                  mobile: AppSpacing.mobileMediumSpace,
                  tablet: AppSpacing.tabletMediumSpace,
                  web: AppSpacing.webMediumSpace,
                ),

                Expanded(
                  child: FutureBuilder<List<AppUser>>(
                    future: physiotherapistsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError) {
                        return const Center(
                          child: ResponsiveText(
                            text: 'Unable to load physiotherapists.',
                            type: AppTextType.smallBody,
                          ),
                        );
                      }

                      final physiotherapists = snapshot.data ?? [];

                      if (physiotherapists.isEmpty) {
                        return const Center(
                          child: Text('No physiotherapists available yet.'),
                        );
                      }

                      return ListView.builder(
                        itemCount: physiotherapists.length,
                        itemBuilder: (context, index) {
                          return _PhysiotherapistCard(
                            physiotherapist: physiotherapists[index],
                            sendConnectionRequest: widget.sendConnectionRequest,
                            createNotification: widget.createNotification,
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhysiotherapistCard extends StatelessWidget {
  final AppUser physiotherapist;
  final SendConnectionRequest sendConnectionRequest;
  final CreateNotification createNotification;

  const _PhysiotherapistCard({
    required this.physiotherapist,
    required this.sendConnectionRequest,
    required this.createNotification,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.surfaceColor,
      child: Padding(
        padding: EdgeInsets.all(width < 600 ? 10 : 14),
        child: Row(
          children: [
            // Profile Picture
            CircleAvatar(
              radius: width < 600 ? 32 : 36,
              backgroundColor: AppColors.backgroundColor,
              backgroundImage:
                  physiotherapist.profilePicture != null &&
                      physiotherapist.profilePicture!.isNotEmpty
                  ? NetworkImage(physiotherapist.profilePicture!)
                  : null,
              child:
                  physiotherapist.profilePicture == null ||
                      physiotherapist.profilePicture!.isEmpty
                  ? const Icon(Icons.person)
                  : null,
            ),

            const SizedBox(width: 12),

            // Physiotherapist Information
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + Verified Icon
                  Row(
                    children: [
                      Flexible(
                        child: ResponsiveText(
                          text: physiotherapist.fullName,
                          type: AppTextType.sectionHeading,
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(
                        Icons.verified,
                        color: AppColors.primaryColor,
                        size: 19,
                      ),
                    ],
                  ),

                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),
                  // Qualification
                  ResponsiveText(
                    text: physiotherapist.qualification ?? '',
                    type: AppTextType.body,
                  ),

                  ResponsiveGap(
                    mobile: AppSpacing.mobileVerySmallSpace,
                    tablet: AppSpacing.tabletVerySmallSpace,
                    web: AppSpacing.webVerySmallSpace,
                  ),

                  // Specialization Container
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: ResponsiveText(
                      text: physiotherapist.specialization ?? '',
                      type: AppTextType.smallBody,
                      customStyle: const TextStyle(
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // Request Button
            ElevatedButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => RequestConditionPopup(
                    onSubmit: (condition, description) async {
                      final patientId = FirebaseAuth.instance.currentUser!.uid;
                      final physiotherapistId = physiotherapist.id;

                      final request = ConnectionRequest(
                        id: '',
                        patientId: patientId,
                        physiotherapistId: physiotherapistId,
                        condition: condition,
                        description: description,
                        status: 'pending',
                        createdAt: DateTime.now(),
                      );

                      try {
                        // Save connection request in Firestore
                        final requestId = await sendConnectionRequest(request);

                        debugPrint('Request saved successfully: $requestId');

                        // Create in-app notification for the patient.
                        await createNotification(
                          NotificationEntity(
                            id: '',
                            userId: patientId,
                            title: 'Connection Request Sent',
                            message: 'Your connection request has been successfully sent to the physiotherapist.',
                            type: NotificationType.connectionRequestSent,
                            createdAt: DateTime.now(),
                            relatedId: requestId,
                          ),
                        );

                        debugPrint(
                          'Patient notification created successfully!',
                        );

                        // Get Firebase authentication token
                        final user = FirebaseAuth.instance.currentUser!;
                        final idToken = await user.getIdToken();

                        // Send notification request to Node.js server
                        final response = await http.post(
                          Uri.parse(
                            'http://localhost:3000/send-connection-notification',
                          ),
                          headers: {
                            'Content-Type': 'application/json',
                            'Authorization': 'Bearer $idToken',
                          },
                          body: jsonEncode({'requestId': requestId}),
                        );

                        if (response.statusCode == 200) {
                          debugPrint('Notification sent successfully!');
                        } else {
                          debugPrint('Notification failed: ${response.body}');
                        }
                      } catch (error) {
                        debugPrint('Request failed: $error');
                        rethrow;
                      }
                    },
                  ),
                );
              },
              icon: const Icon(Icons.send_outlined, size: 16),
              label: ResponsiveText(
                text: 'Request',
                type: AppTextType.label,
                customStyle: TextStyle(color: AppColors.surfaceColor),
              ),
              style: AppButtonTheme.primary(
                height: AppDimensions.mediumButtonHeight,
                horizontalPadding: width < 600 ? 10 : 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
