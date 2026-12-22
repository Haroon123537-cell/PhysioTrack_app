import 'package:flutter/material.dart';

import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';

class PatientSelectionDropdown extends StatelessWidget {
  final List<PatientDropdownData> patients;
  final String? selectedPatientId;
  final ValueChanged<String?> onChanged;

  const PatientSelectionDropdown({
    super.key,
    required this.patients,
    required this.selectedPatientId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final horizontalGap = width < 600
        ? AppSpacing.mobileMediumSpace
        : width < 1024
        ? AppSpacing.tabletMediumSpace
        : AppSpacing.webMediumSpace;

    return SizedBox(
      height: 96,
      child: DropdownButtonFormField<String>(
        initialValue: selectedPatientId,
        isExpanded: true,
        isDense: false,
        itemHeight: 76,

        decoration: const InputDecoration(
          isDense: false,
          constraints: BoxConstraints(minHeight: 90),
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),

        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.textColor,
        ),

        items: patients.map((patient) {
          return DropdownMenuItem<String>(
            value: patient.id,
            child: _PatientDropdownContent(
              patient: patient,
              width: width,
              horizontalGap: horizontalGap,
            ),
          );
        }).toList(),

        selectedItemBuilder: (context) {
          return patients.map((patient) {
            return _PatientDropdownContent(
              patient: patient,
              width: width,
              horizontalGap: horizontalGap,
            );
          }).toList();
        },

        onChanged: onChanged,
      ),
    );
  }
}

class PatientDropdownData {
  final String id;
  final String name;
  final String gender;
  final int age;
  final String condition;

  const PatientDropdownData({
    required this.id,
    required this.name,
    required this.gender,
    required this.age,
    required this.condition,
  });
}

class _PatientDropdownContent extends StatelessWidget {
  final PatientDropdownData patient;
  final double width;
  final double horizontalGap;

  const _PatientDropdownContent({
    required this.patient,
    required this.width,
    required this.horizontalGap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: width < 600
                ? 25
                : width < 1024
                ? 28
                : 30,
            backgroundColor: AppColors.backgroundColor,
            child: Icon(
              Icons.person_outline_rounded,
              color: AppColors.primaryColor,
              size: AppDimensions.inputIconSize(width),
            ),
          ),

          SizedBox(width: horizontalGap),

          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  patient.name,
                  style: width < 600
                      ? MobileTextStyles.cardTitle
                      : width < 1024
                      ? TabletTextStyles.cardTitle
                      : WebTextStyles.cardTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                Text(
                  '${patient.gender}  •  ${patient.age} years  •  ${patient.condition}',
                  style: CommonTextStyles.smallBody,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
