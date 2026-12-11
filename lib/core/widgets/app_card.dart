import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
    this.selected = false,
    this.borderRadius = AppRadii.large,
    this.showShadow = true,
    this.border,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool selected;
  final double borderRadius;
  final bool showShadow;
  final Border? border;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final decoration = BoxDecoration(
      color: AppColors.card,
      borderRadius: radius,
      border:
          border ??
          (selected
              ? Border.all(color: AppColors.ink, width: 2)
              : Border.all(color: AppColors.border.withValues(alpha: 0.55))),
      boxShadow: showShadow
          ? [
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.1),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ]
          : null,
    );

    return DecoratedBox(
      decoration: decoration,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
