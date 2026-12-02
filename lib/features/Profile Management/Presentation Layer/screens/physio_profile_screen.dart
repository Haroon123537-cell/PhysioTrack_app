import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';

class PhysioProfileScreen extends StatefulWidget {
  const PhysioProfileScreen({super.key});

  @override
  State<PhysioProfileScreen> createState() => _PhysioProfileScreenState();
}

class _PhysioProfileScreenState extends State<PhysioProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: AppColors.backgroundColor);
  }
}
