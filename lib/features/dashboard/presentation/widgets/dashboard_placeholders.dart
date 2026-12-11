import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';

class DashboardSectionPlaceholder extends StatelessWidget {
  const DashboardSectionPlaceholder({
    super.key,
    required this.title,
    required this.message,
    required this.icon,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lilac,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  'À venir',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: AppColors.lilacForeground),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Aucune donnée de démonstration affichée',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.mutedForeground),
          ),
        ],
      ),
    );
  }
}

class DashboardQuickActions extends StatelessWidget {
  const DashboardQuickActions({super.key, required this.onSelect});

  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    const actions = [
      _DashboardAction(
        id: 'find',
        title: 'Trouver un trajet',
        hint: 'Cherche une place disponible.',
        icon: Icons.search_rounded,
        color: AppColors.primary,
        foreground: AppColors.primaryForeground,
      ),
      _DashboardAction(
        id: 'publish',
        title: 'Publier un trajet',
        hint: 'Propose les places disponibles.',
        icon: Icons.add_circle_outline_rounded,
        color: AppColors.ink,
        foreground: AppColors.inkForeground,
      ),
      _DashboardAction(
        id: 'reservations',
        title: 'Mes réservations',
        hint: 'Suis tes demandes de places.',
        icon: Icons.calendar_month_rounded,
        color: AppColors.lilac,
        foreground: AppColors.lilacForeground,
      ),
      _DashboardAction(
        id: 'activity',
        title: 'Activité et historique',
        hint: 'Retrouve tes réservations et trajets publiés.',
        icon: Icons.history_rounded,
        color: AppColors.muted,
        foreground: AppColors.ink,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Actions rapides',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final action in actions) ...[
          _ActionCard(action: action, onTap: () => onSelect(action.id)),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _DashboardAction {
  const _DashboardAction({
    required this.id,
    required this.title,
    required this.hint,
    required this.icon,
    required this.color,
    required this.foreground,
  });

  final String id;
  final String title;
  final String hint;
  final IconData icon;
  final Color color;
  final Color foreground;
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.action, required this.onTap});

  final _DashboardAction action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: action.color,
      borderRadius: BorderRadius.circular(AppRadii.large),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.large),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Icon(action.icon, color: action.foreground, size: 24),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      action.title,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(color: action.foreground),
                    ),
                    Text(
                      action.hint,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: action.foreground.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_outward_rounded, color: action.foreground),
            ],
          ),
        ),
      ),
    );
  }
}

class DashboardFeaturePlaceholder extends StatelessWidget {
  const DashboardFeaturePlaceholder({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.onBack,
  });

  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: AppCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 48, color: AppColors.primary),
                const SizedBox(height: AppSpacing.md),
                Text(title, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Cette fonctionnalité n’est pas encore migrée. '
                  'Aucune donnée ou action simulée n’est proposée.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.mutedForeground),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Retour',
                  icon: Icons.arrow_back_rounded,
                  variant: AppButtonVariant.ink,
                  expand: true,
                  onPressed: onBack,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DashboardSessionNotice extends StatelessWidget {
  const DashboardSessionNotice({
    super.key,
    required this.isLoading,
    this.errorMessage,
  });

  final bool isLoading;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    if (!isLoading && errorMessage == null) return const SizedBox.shrink();
    final isError = errorMessage != null;
    final color = isError ? AppColors.destructive : AppColors.ink;
    final message = errorMessage ?? 'Vérification de la session…';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isError
            ? AppColors.destructive.withValues(alpha: 0.08)
            : AppColors.muted,
        borderRadius: BorderRadius.circular(AppRadii.medium),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline_rounded : Icons.sync_rounded,
            color: color,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
