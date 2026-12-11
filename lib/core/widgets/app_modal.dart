import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

Future<T?> showAppModal<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
  String? eyebrow,
  bool isDismissible = true,
}) {
  final isCompact = MediaQuery.sizeOf(context).width < 600;
  if (isCompact) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      isDismissible: isDismissible,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AppModal(
        title: title,
        eyebrow: eyebrow,
        isBottomSheet: true,
        child: builder(context),
      ),
    );
  }

  return showDialog<T>(
    context: context,
    barrierDismissible: isDismissible,
    builder: (context) =>
        AppModal(title: title, eyebrow: eyebrow, child: builder(context)),
  );
}

class AppModal extends StatelessWidget {
  const AppModal({
    super.key,
    required this.title,
    required this.child,
    this.eyebrow,
    this.isBottomSheet = false,
  });

  final String title;
  final String? eyebrow;
  final Widget child;
  final bool isBottomSheet;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.vertical(
      top: Radius.circular(isBottomSheet ? AppRadii.modal : AppRadii.large),
      bottom: Radius.circular(isBottomSheet ? 0 : AppRadii.large),
    );
    final content = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: isBottomSheet ? double.infinity : 520,
        maxHeight: MediaQuery.sizeOf(context).height * 0.92,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(color: AppColors.card, borderRadius: radius),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (eyebrow case final text?) ...[
                          Text(
                            text.toUpperCase(),
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: AppColors.primary,
                                  letterSpacing: 1.2,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                        ],
                        Text(
                          title,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  IconButton.filledTonal(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Flexible(child: SingleChildScrollView(child: child)),
            ],
          ),
        ),
      ),
    );

    if (isBottomSheet) {
      return Align(alignment: Alignment.bottomCenter, child: content);
    }

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(AppSpacing.xl),
      child: content,
    );
  }
}
