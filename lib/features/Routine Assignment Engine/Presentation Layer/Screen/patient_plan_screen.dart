import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';

class PatientPlanScreen extends StatefulWidget {
  const PatientPlanScreen({super.key});

  @override
  State<PatientPlanScreen> createState() => _PatientPlanScreenState();
}

class _PatientPlanScreenState extends State<PatientPlanScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: AppColors.backgroundColor);
  }
}
