import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';

class AssignNewPlanScreen extends StatefulWidget {
  const AssignNewPlanScreen({super.key});

  @override
  State<AssignNewPlanScreen> createState() => _AssignNewPlanScreenState();
}

class _AssignNewPlanScreenState extends State<AssignNewPlanScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: AppColors.backgroundColor);
  }
}
