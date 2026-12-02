import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

class ResponsiveFormCard extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? contentPadding;

  const ResponsiveFormCard({
    super.key,
    required this.child,
    this.maxWidth = 560,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        late double screenPadding;

        if (width < 600) {
          screenPadding = AppSpacing.mobileScreenPadding;
        } else if (width < 1024) {
          screenPadding = AppSpacing.tabletScreenPadding;
        } else {
          screenPadding = AppSpacing.webScreenPadding;
        }

        return Padding(
          // Outside space around the card
          padding: EdgeInsets.symmetric(horizontal: screenPadding),

          child: Center(
            child: ConstrainedBox(
              // Maximum card width
              constraints: BoxConstraints(maxWidth: maxWidth),

              child: Card(
                child: Padding(
                  // Inside space of the card
                  padding: contentPadding ?? EdgeInsets.all(screenPadding),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
