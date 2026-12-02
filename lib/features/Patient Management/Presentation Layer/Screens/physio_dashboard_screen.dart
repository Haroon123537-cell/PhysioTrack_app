import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';

class PhysioDashboardScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<PhysioDashboardScreen> createState() => _PhysioDashboardScreenState();
}

class _PhysioDashboardScreenState extends State<PhysioDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: AppColors.backgroundColor);
  }
}
