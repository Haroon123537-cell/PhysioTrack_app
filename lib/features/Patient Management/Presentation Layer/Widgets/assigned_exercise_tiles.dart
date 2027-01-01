import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';
import 'package:url_launcher/url_launcher.dart';

class AssignedExerciseTile extends StatelessWidget {
  final String title;
  final String description;
  final String sets;
  final String reps;
  final String holdDuration;
  final String videoUrl;

  const AssignedExerciseTile({
    super.key,
    required this.title,
    required this.description,
    required this.sets,
    required this.reps,
    required this.holdDuration,
    required this.videoUrl,
  });

  Future<void> _openVideo() async {
    final uri = Uri.tryParse(videoUrl);

    if (uri == null || !uri.hasScheme) return;

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        title: ResponsiveText(text: title, type: AppTextType.cardTitle),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ResponsiveGap(
              mobile: AppSpacing.mobileVerySmallSpace,
              tablet: AppSpacing.tabletVerySmallSpace,
              web: AppSpacing.webVerySmallSpace,
            ),
            ResponsiveText(text: description, type: AppTextType.smallBody),
            ResponsiveGap(
              mobile: AppSpacing.mobileSmallSpace,
              tablet: AppSpacing.tabletSmallSpace,
              web: AppSpacing.webSmallSpace,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _detailChip(Icons.layers_outlined, '$sets Sets'),
                _detailChip(Icons.autorenew, '$reps Reps'),
                _detailChip(Icons.timer_outlined, holdDuration),
              ],
            ),
          ],
        ),
        trailing: TextButton.icon(
          onPressed: videoUrl.trim().isEmpty ? null : _openVideo,
          style: TextButton.styleFrom(
            backgroundColor: AppColors.backgroundColor,
            foregroundColor: AppColors.primaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          icon: Icon(
            Icons.play_arrow,
            size: AppDimensions.buttonIconSize(width),
          ),
          label: ResponsiveText(
            text: 'Watch Video',
            type: AppTextType.label,
            customStyle: TextStyle(
              color: AppColors.primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailChip(IconData icon, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: AppColors.primaryColor,
            size: AppDimensions.buttonIconSize(0),
          ),
          ResponsiveGap(
            mobile: AppSpacing.mobileVerySmallSpace,
            tablet: AppSpacing.tabletVerySmallSpace,
            web: AppSpacing.webVerySmallSpace,
            axis: Axis.horizontal,
          ),
          ResponsiveText(
            text: value,
            type: AppTextType.smallBody,
            customStyle: TextStyle(color: AppColors.textColor),
          ),
        ],
      ),
    );
  }
}
