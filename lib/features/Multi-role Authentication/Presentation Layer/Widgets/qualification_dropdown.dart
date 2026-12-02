import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';

class QualificationDropdown extends StatelessWidget {
  final ValueChanged<String?> onSelected;

  const QualificationDropdown({super.key, required this.onSelected});

  static const List<String> qualifications = [
    'Doctor of Physical Therapy (DPT)',
    'Bachelor of Physiotherapy (BPT)',
    'Bachelor of Science in Physiotherapy',
    'Master of Physiotherapy (MPT)',
    'Master of Science in Physiotherapy',
    'MPhil in Physiotherapy',
    'PhD in Physiotherapy',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    return DropdownMenu<String>(
      expandedInsets: EdgeInsets.zero,
      hintText: 'Select Qualification',
      leadingIcon: const Icon(Icons.school_outlined),
      textStyle: CommonTextStyles.smallBody,
      menuHeight: 250,
      enableFilter: true,
      enableSearch: true,
      requestFocusOnTap: true,

      dropdownMenuEntries: qualifications.map((qualification) {
        return DropdownMenuEntry<String>(
          value: qualification,
          label: qualification,
        );
      }).toList(),

      onSelected: onSelected,
    );
  }
}
