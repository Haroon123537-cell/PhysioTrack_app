import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';

class RoleSelectionCard extends StatelessWidget {
  final String role;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const RoleSelectionCard({
    super.key,
    required this.role,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final double iconSize;
    final double cardHeight;

    if (width < 600) {
      iconSize = 29;
      cardHeight = 80;
    } else if (width < 1024) {
      iconSize = 35;
      cardHeight = 90;
    } else {
      iconSize = 40;
      cardHeight = 110;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: cardHeight,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFE8F7F4) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? AppColors.primaryColor
                  : AppColors.borderColor,
              width: isSelected ? 2.5 : 1.5,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: iconSize,
                      color: isSelected
                          ? AppColors.primaryColor
                          : Colors.black87,
                    ),

                    const SizedBox(height: 5),
                    ResponsiveText(
                      text: role,
                      type: AppTextType.cardTitle,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              if (isSelected)
                Positioned(
                  top: 10,
                  right: 10,
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.primaryColor,
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
