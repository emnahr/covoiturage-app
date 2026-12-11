import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Avatar circulaire avec les initiales du nom (couleur stable selon le nom).
class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, required this.name, this.size = 72});

  final String name;
  final double size;

  static const _palette = [
    (AppColors.primary, AppColors.primaryForeground),
    (AppColors.sun, AppColors.ink),
    (AppColors.mint, AppColors.mintForeground),
    (AppColors.lilac, AppColors.ink),
    (AppColors.ink, AppColors.inkForeground),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = _palette[_hash(name) % _palette.length];
    return Semantics(
      label: 'Avatar de $name',
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.$1,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.card, width: 3),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          _initials(name),
          style: TextStyle(
            color: colors.$2,
            fontSize: size * 0.38,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  static String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return (parts.first.characters.first + parts.last.characters.first)
        .toUpperCase();
  }

  static int _hash(String value) =>
      value.codeUnits.fold<int>(7, (hash, unit) => (hash * 31 + unit) & 0x7fffffff);
}
