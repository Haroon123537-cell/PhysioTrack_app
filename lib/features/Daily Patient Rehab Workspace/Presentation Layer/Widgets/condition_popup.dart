import 'package:flutter/material.dart';

import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/theme/app%20button_theme.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';

class RequestConditionPopup extends StatefulWidget {
  final Function(String condition) onSubmit;

  const RequestConditionPopup({super.key, required this.onSubmit});

  @override
  State<RequestConditionPopup> createState() => _RequestConditionPopupState();
}

class _RequestConditionPopupState extends State<RequestConditionPopup> {
  final TextEditingController _conditionController = TextEditingController();

  String? _errorText;

  @override
  void dispose() {
    _conditionController.dispose();
    super.dispose();
  }

  void _submitRequest() {
    final condition = _conditionController.text.trim();

    if (condition.isEmpty) {
      setState(() {
        _errorText = 'Please enter your condition.';
      });
      return;
    }

    widget.onSubmit(condition);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surfaceColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        width: 480,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Close Button
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.backgroundColor,
                  foregroundColor: const Color(0xFF172B43),
                ),
              ),
            ),

            // Heading
            const ResponsiveText(
              text: 'Enter Your Condition',
              type: AppTextType.sectionHeading,
            ),

            ResponsiveGap(
              mobile: AppSpacing.mobileSmallSpace,
              tablet: AppSpacing.tabletSmallSpace,
              web: AppSpacing.webSmallSpace,
            ),
            // Description
            ResponsiveText(
              text: 'Briefly describe your injury or condition so your physiotherapist can understand your needs.',
              type: AppTextType.body,
            ),

            ResponsiveGap(
              mobile: AppSpacing.mobileMediumSpace,
              tablet: AppSpacing.tabletMediumSpace,
              web: AppSpacing.webMediumSpace,
            ),

            // Condition TextField
            TextField(
              controller: _conditionController,
              maxLines: 4,
              minLines: 3,
              maxLength: 300,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) {
                if (_errorText != null) {
                  setState(() {
                    _errorText = null;
                  });
                }
              },
              decoration: InputDecoration(
                hintText: 'Type your condition here...',
                hintStyle: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 15,
                ),
                filled: true,
                fillColor: AppColors.backgroundColor,
                errorText: _errorText,
                contentPadding: const EdgeInsets.all(16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFF80CBC4)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFF80CBC4)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: AppColors.primaryColor,
                    width: 1.5,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Request Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _submitRequest,
                icon: const Icon(Icons.send_outlined, size: 18),
                label: const ResponsiveText(
                  text: 'Request',
                  type: AppTextType.label,
                  customStyle: TextStyle(color: Colors.white),
                ),
                style: AppButtonTheme.primary(
                  height: AppDimensions.mediumButtonHeight,
                  horizontalPadding: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
