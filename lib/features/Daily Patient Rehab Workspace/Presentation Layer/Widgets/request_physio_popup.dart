import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app%20button_theme.dart';

import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Entities/user.dart';

import 'package:physiotrack_app/features/Daily Patient Rehab Workspace/Domain Layer/Usecase/get_physios.dart';

class RequestPhysiotherapistPopup extends StatefulWidget {
  final GetPhysiotherapists getPhysiotherapists;

  const RequestPhysiotherapistPopup({
    super.key,
    required this.getPhysiotherapists,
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

  const _PhysiotherapistCard({required this.physiotherapist});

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
                // Request functionality will be implemented later.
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
