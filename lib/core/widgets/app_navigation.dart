import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_logo_mark.dart';

class AppNavigationItem {
  const AppNavigationItem({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.icon,
    this.badge,
    this.emphasized = false,
  });

  final String id;
  final String label;
  final String shortLabel;
  final IconData icon;
  final int? badge;
  final bool emphasized;
}

abstract final class AppIcons {
  static const home = Icons.home_rounded;
  static const search = Icons.search_rounded;
  static const publish = Icons.add_circle_outline_rounded;
  static const reservations = Icons.calendar_month_rounded;
  static const trips = Icons.directions_car_filled_outlined;
  static const messages = Icons.chat_bubble_outline_rounded;
  static const profile = Icons.person_outline_rounded;
  static const notifications = Icons.notifications_none_rounded;
  static const verified = Icons.verified_rounded;
  static const location = Icons.place_outlined;
  static const departure = Icons.navigation_outlined;
  static const star = Icons.star_rounded;
}

class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({
    super.key,
    required this.items,
    required this.selectedId,
    required this.onSelected,
  });

  final List<AppNavigationItem> items;
  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Container(
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(AppRadii.large),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.18),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            for (final item in items)
              Expanded(
                child: item.emphasized
                    ? _EmphasizedNavigationItem(
                        item: item,
                        selected: selectedId == item.id,
                        onTap: () => onSelected(item.id),
                      )
                    : _BottomNavigationItem(
                        item: item,
                        selected: selectedId == item.id,
                        onTap: () => onSelected(item.id),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BottomNavigationItem extends StatelessWidget {
  const _BottomNavigationItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AppNavigationItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? AppColors.sunForeground
        : AppColors.inkForeground;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: Tooltip(
        message: item.label,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.medium),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            decoration: BoxDecoration(
              color: selected ? AppColors.sun : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadii.medium),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(item.icon, size: 22, color: foreground),
                    if (item.badge case final badge? when badge > 0)
                      Positioned(
                        right: -9,
                        top: -7,
                        child: _Badge(value: badge),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  item.shortLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: foreground, fontSize: 10),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmphasizedNavigationItem extends StatelessWidget {
  const _EmphasizedNavigationItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AppNavigationItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: Transform.translate(
        offset: const Offset(0, -16),
        child: Tooltip(
          message: item.label,
          child: Material(
            color: AppColors.primary,
            shape: const CircleBorder(
              side: BorderSide(color: AppColors.background, width: 4),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: SizedBox.square(
                dimension: 56,
                child: Icon(
                  item.icon,
                  size: 26,
                  color: AppColors.primaryForeground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AppSideNavigation extends StatelessWidget {
  const AppSideNavigation({
    super.key,
    required this.items,
    required this.selectedId,
    required this.onSelected,
    this.expanded = true,
    this.footer,
    this.tagline = 'On partage la route',
  });

  final List<AppNavigationItem> items;
  final String selectedId;
  final ValueChanged<String> onSelected;
  final bool expanded;
  final Widget? footer;
  final String tagline;

  @override
  Widget build(BuildContext context) {
    final width = expanded ? 256.0 : 80.0;
    return SizedBox(
      width: width,
      child: Container(
        margin: EdgeInsets.all(expanded ? 12 : 8),
        padding: EdgeInsets.all(expanded ? 16 : 6),
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(AppRadii.modal),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: expanded
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              children: [
                const AppLogoMark(size: 44),
                if (expanded) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Wassalni',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(color: AppColors.inkForeground),
                        ),
                        Text(
                          tagline,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.inkForeground.withValues(
                                  alpha: 0.65,
                                ),
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.separated(
                itemCount: items.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.xs),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final selected = item.id == selectedId;
                  return _SideNavigationItem(
                    item: item,
                    selected: selected,
                    expanded: expanded,
                    onTap: () => onSelected(item.id),
                  );
                },
              ),
            ),
            if (footer != null && expanded) ...[
              const SizedBox(height: AppSpacing.md),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}

class AppNavigationShell extends StatelessWidget {
  const AppNavigationShell({
    super.key,
    required this.child,
    required this.items,
    required this.selectedId,
    required this.onSelected,
    this.compactItems,
    this.footer,
  });

  final Widget child;
  final List<AppNavigationItem> items;
  final List<AppNavigationItem>? compactItems;
  final String selectedId;
  final ValueChanged<String> onSelected;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 768) {
          return Scaffold(
            body: SafeArea(child: child),
            bottomNavigationBar: AppBottomNavigationBar(
              items: compactItems ?? items,
              selectedId: selectedId,
              onSelected: onSelected,
            ),
          );
        }

        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                AppSideNavigation(
                  items: items,
                  selectedId: selectedId,
                  onSelected: onSelected,
                  expanded: constraints.maxWidth >= 1024,
                  footer: footer,
                ),
                Expanded(child: child),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SideNavigationItem extends StatelessWidget {
  const _SideNavigationItem({
    required this.item,
    required this.selected,
    required this.expanded,
    required this.onTap,
  });

  final AppNavigationItem item;
  final bool selected;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? AppColors.sunForeground
        : AppColors.inkForeground.withValues(alpha: 0.75);
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: Tooltip(
        message: expanded ? '' : item.label,
        child: Material(
          color: selected ? AppColors.sun : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadii.medium),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.medium),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: expanded ? 12 : 4,
                vertical: 12,
              ),
              child: Row(
                mainAxisAlignment: expanded
                    ? MainAxisAlignment.start
                    : MainAxisAlignment.center,
                children: [
                  Icon(item.icon, size: 21, color: foreground),
                  if (expanded) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(color: foreground),
                      ),
                    ),
                    if (item.badge case final badge? when badge > 0)
                      _Badge(value: badge),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: Text(
        '$value',
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: AppColors.primaryForeground, fontSize: 10),
      ),
    );
  }
}
