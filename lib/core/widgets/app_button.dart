import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum AppButtonVariant { primary, outlined, ink, text }

class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.iconAtEnd = false,
    this.expand = false,
    this.isLoading = false,
    this.height = 52,
    this.borderRadius = AppRadii.pill,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool iconAtEnd;
  final bool expand;
  final bool isLoading;
  final double height;
  final double borderRadius;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.isLoading;
    final background = switch (widget.variant) {
      AppButtonVariant.primary => AppColors.primary,
      AppButtonVariant.outlined || AppButtonVariant.text => AppColors.card,
      AppButtonVariant.ink => AppColors.ink,
    };
    final foreground = switch (widget.variant) {
      AppButtonVariant.primary => AppColors.primaryForeground,
      AppButtonVariant.outlined ||
      AppButtonVariant.text => AppColors.foreground,
      AppButtonVariant.ink => AppColors.inkForeground,
    };
    final border = switch (widget.variant) {
      AppButtonVariant.outlined => Border.all(color: AppColors.ink, width: 2),
      _ => null,
    };
    final hasPopShadow = widget.variant != AppButtonVariant.text;
    final radius = BorderRadius.circular(widget.borderRadius);

    final button = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      height: widget.height,
      transform: Matrix4.translationValues(0, _pressed && enabled ? 3 : 0, 0),
      decoration: BoxDecoration(
        color: background.withValues(alpha: enabled ? 1 : 0.6),
        border: border,
        borderRadius: radius,
        boxShadow: hasPopShadow
            ? [
                BoxShadow(
                  color: AppColors.ink,
                  offset: Offset(0, _pressed && enabled ? 1 : 4),
                  blurRadius: 0,
                ),
              ]
            : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: widget.onPressed,
          onHighlightChanged: (value) => setState(() => _pressed = value),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Row(
              mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.isLoading) ...[
                  SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(foreground),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ] else if (widget.icon != null && !widget.iconAtEnd) ...[
                  Icon(widget.icon, size: 20, color: foreground),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Text(
                  widget.label,
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: foreground),
                ),
                if (!widget.isLoading &&
                    widget.icon != null &&
                    widget.iconAtEnd) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Icon(widget.icon, size: 20, color: foreground),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    return widget.expand
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }
}
