import 'package:flutter/material.dart';

class ResponsiveGap extends StatelessWidget {
  final double mobile;
  final double tablet;
  final double web;

  // Vertical or horizontal spacing
  final Axis axis;

  const ResponsiveGap({
    super.key,
    required this.mobile,
    required this.tablet,
    required this.web,
    this.axis = Axis.vertical,
  });

  @override
  Widget build(BuildContext context) {
    // Get the complete application window width
    final width = MediaQuery.sizeOf(context).width;

    late double gap;

    if (width < 600) {
      gap = mobile;
    } else if (width < 1024) {
      gap = tablet;
    } else {
      gap = web;
    }

    // Return vertical or horizontal gap
    return axis == Axis.vertical ? SizedBox(height: gap) : SizedBox(width: gap);
  }
}
