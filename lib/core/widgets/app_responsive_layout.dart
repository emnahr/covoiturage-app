import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AppResponsiveContent extends StatelessWidget {
  const AppResponsiveContent({
    super.key,
    required this.child,
    this.maxWidth = 1280,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = switch (width) {
      < 600 => AppSpacing.md,
      < 1024 => AppSpacing.xl,
      _ => AppSpacing.xxxl,
    };

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: child,
        ),
      ),
    );
  }
}

class AppResponsiveColumns extends StatelessWidget {
  const AppResponsiveColumns({
    super.key,
    required this.primary,
    required this.secondary,
    this.secondaryWidth = 352,
    this.breakpoint = 960,
    this.gap = AppSpacing.xl,
  });

  final Widget primary;
  final Widget secondary;
  final double secondaryWidth;
  final double breakpoint;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < breakpoint) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              primary,
              SizedBox(height: gap),
              secondary,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: primary),
            SizedBox(width: gap),
            SizedBox(width: secondaryWidth, child: secondary),
          ],
        );
      },
    );
  }
}
